import 'package:drift/drift.dart';

import '../../shared/models/app_settings.dart';
import '../../shared/models/speed_test_record.dart';
import '../../shared/models/usage_models.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Local-first Drift/SQLite database for DataWatch.
///
/// Timestamps are stored in UTC epoch milliseconds; reports aggregate
/// using the user's local timezone (TECHNICAL_SPEC §5).
@DriftDatabase(tables: [SpeedTestRecords, UsageSnapshots])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  // ---------------------------------------------------------------
  // Settings (single-row table managed manually).
  // ---------------------------------------------------------------

  Future<AppSettings> loadSettings() async {
    final rows = await customSelect('SELECT * FROM app_settings WHERE id = 1')
        .get();
    if (rows.isEmpty) return AppSettings.defaults;
    return AppSettings.fromDbRow(rows.first.data);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final row = settings.toDbRow();
    await customStatement(
      'INSERT INTO app_settings (id, theme, monitoring_enabled, '
      'notification_enabled, sampling_interval, data_cycle_start_day, '
      'data_allowance, warning_threshold, retention_days, display_units) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) '
      'ON CONFLICT(id) DO UPDATE SET theme = excluded.theme, '
      'monitoring_enabled = excluded.monitoring_enabled, '
      'notification_enabled = excluded.notification_enabled, '
      'sampling_interval = excluded.sampling_interval, '
      'data_cycle_start_day = excluded.data_cycle_start_day, '
      'data_allowance = excluded.data_allowance, '
      'warning_threshold = excluded.warning_threshold, '
      'retention_days = excluded.retention_days, '
      'display_units = excluded.display_units',
      [
        row['id'],
        row['theme'],
        row['monitoring_enabled'],
        row['notification_enabled'],
        row['sampling_interval'],
        row['data_cycle_start_day'],
        row['data_allowance'],
        row['warning_threshold'],
        row['retention_days'],
        row['display_units'],
      ],
    );
  }

  // ---------------------------------------------------------------
  // Speed tests
  // ---------------------------------------------------------------

  Future<void> insertSpeedTest(SpeedTestRecord record) async {
    final row = record.toDbRow();
    await into(speedTestRecords).insert(SpeedTestRecordsCompanion.insert(
      startedAt: row['started_at'] as int,
      completedAt: row['completed_at'] as int,
      networkType: row['network_type'] as String,
      serverName: row['server_name'] as String,
      downloadBps: row['download_bps'] as double,
      uploadBps: row['upload_bps'] as double,
      latencyMs: Value(row['latency_ms'] as double?),
      jitterMs: Value(row['jitter_ms'] as double?),
      packetLossPercent: Value(row['packet_loss_percent'] as double?),
      latencyMethod: Value(row['latency_method'] as String?),
      bytesDownloaded: row['bytes_downloaded'] as int,
      bytesUploaded: row['bytes_uploaded'] as int,
      testStatus: row['test_status'] as String,
      serverUrl: Value(row['server_url'] as String?),
    ));
  }

  Future<List<SpeedTestRecord>> speedTestHistory({int limit = 50}) async {
    final rows = await (select(speedTestRecords)
          ..orderBy([(s) => OrderingTerm.desc(s.completedAt)])
          ..limit(limit))
        .get();
    return rows.map(_rowToRecord).toList();
  }

  Future<void> deleteAllSpeedTests() => delete(speedTestRecords).go();

  /// Tests whose completion time falls in [startMs, endMs] (UTC millis).
  Future<List<SpeedTestRecord>> speedTestsBetween(int startMs, int endMs) async {
    final rows = await (select(speedTestRecords)
          ..where((s) => s.completedAt.isBetweenValues(startMs, endMs))
          ..orderBy([(s) => OrderingTerm.desc(s.completedAt)]))
        .get();
    return rows.map(_rowToRecord).toList();
  }

  SpeedTestRecord _rowToRecord(SpeedTestRow r) => SpeedTestRecord(
        id: r.id,
        startedAt: DateTime.fromMillisecondsSinceEpoch(r.startedAt),
        completedAt: DateTime.fromMillisecondsSinceEpoch(r.completedAt),
        networkType: r.networkType,
        serverName: r.serverName,
        downloadBps: r.downloadBps,
        uploadBps: r.uploadBps,
        latencyMs: r.latencyMs,
        jitterMs: r.jitterMs,
        packetLossPercent: r.packetLossPercent,
        latencyMethod: r.latencyMethod,
        bytesDownloaded: r.bytesDownloaded,
        bytesUploaded: r.bytesUploaded,
        status: r.testStatus,
        serverUrl: r.serverUrl,
      );

  // ---------------------------------------------------------------
  // Usage snapshots
  // ---------------------------------------------------------------

  Future<void> insertUsageSnapshot(UsageSnapshot snapshot) async {
    await into(usageSnapshots).insert(UsageSnapshotsCompanion.insert(
      timestamp: snapshot.timestamp.millisecondsSinceEpoch,
      wifiReceivedBytes: snapshot.wifiRx,
      wifiSentBytes: snapshot.wifiTx,
      mobileReceivedBytes: snapshot.mobileRx,
      mobileSentBytes: snapshot.mobileTx,
      totalReceivedBytes: snapshot.totalRx,
      totalSentBytes: snapshot.totalTx,
      dataSource: snapshot.dataSource,
    ));
  }

  /// Raw snapshots in [startMs, endMs) ordered by timestamp.
  Future<List<UsageSnapshot>> snapshotsBetween(int startMs, int endMs) async {
    final rows = await (select(usageSnapshots)
          ..where((s) => s.timestamp.isBetweenValues(startMs, endMs))
          ..orderBy([(s) => OrderingTerm.asc(s.timestamp)]))
        .get();
    return rows.map(_rowToSnapshot).toList();
  }

  /// Latest snapshot at or before [tsMs] (anchor for period deltas).
  Future<UsageSnapshot?> snapshotAtOrBefore(int tsMs) async {
    final rows = await (select(usageSnapshots)
          ..where((s) => s.timestamp.isSmallerOrEqualValue(tsMs))
          ..orderBy([(s) => OrderingTerm.desc(s.timestamp)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : _rowToSnapshot(rows.first);
  }

  /// Latest snapshot overall.
  Future<UsageSnapshot?> latestSnapshot() async {
    final rows = await (select(usageSnapshots)
          ..orderBy([(s) => OrderingTerm.desc(s.timestamp)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : _rowToSnapshot(rows.first);
  }

  Future<void> deleteAllUsageSnapshots() => delete(usageSnapshots).go();

  /// Delete rows older than [days] days; returns rows removed.
  Future<int> purgeOlderThan(int days) async {
    final cutoff = DateTime.now().toUtc().subtract(Duration(days: days));
    return (delete(usageSnapshots)
          ..where((s) => s.timestamp.isSmallerThanValue(
              cutoff.millisecondsSinceEpoch)))
        .go();
  }

  UsageSnapshot _rowToSnapshot(UsageSnapshotRow r) => UsageSnapshot(
        id: r.id,
        timestamp: DateTime.fromMillisecondsSinceEpoch(r.timestamp),
        wifiRx: r.wifiReceivedBytes,
        wifiTx: r.wifiSentBytes,
        mobileRx: r.mobileReceivedBytes,
        mobileTx: r.mobileSentBytes,
        totalRx: r.totalReceivedBytes,
        totalTx: r.totalSentBytes,
        dataSource: r.dataSource,
      );

  // ---------------------------------------------------------------
  // Migrations
  // ---------------------------------------------------------------

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createTable(speedTestRecords);
          await m.createTable(usageSnapshots);
          await customStatement(
            'CREATE TABLE IF NOT EXISTS app_settings ('
            'id INTEGER PRIMARY KEY, '
            "theme TEXT NOT NULL DEFAULT 'system', "
            'monitoring_enabled INTEGER NOT NULL DEFAULT 0, '
            'notification_enabled INTEGER NOT NULL DEFAULT 0, '
            'sampling_interval INTEGER NOT NULL DEFAULT 2, '
            'data_cycle_start_day INTEGER NOT NULL DEFAULT 1, '
            'data_allowance INTEGER NOT NULL DEFAULT 0, '
            'warning_threshold INTEGER NOT NULL DEFAULT 80, '
            'retention_days INTEGER NOT NULL DEFAULT 90, '
            "display_units TEXT NOT NULL DEFAULT 'decimal')",
          );
        },
        onUpgrade: (m, from, to) async {
          // Schema v1 is the initial version. Future migrations go here.
        },
      );
}
