import 'package:drift/drift.dart';

/// Speed-test results (TECHNICAL_SPEC §5).
/// Row class is named *Row to avoid clashing with domain models.
@DataClassName('SpeedTestRow')
class SpeedTestRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  /// UTC epoch millis.
  IntColumn get startedAt => integer()();
  IntColumn get completedAt => integer()();
  TextColumn get networkType => text()();
  TextColumn get serverName => text()();
  RealColumn get downloadBps => real()();
  RealColumn get uploadBps => real()();
  RealColumn get latencyMs => real().nullable()();
  RealColumn get jitterMs => real().nullable()();
  RealColumn get packetLossPercent => real().nullable()();
  TextColumn get latencyMethod => text().nullable()();
  IntColumn get bytesDownloaded => integer()();
  IntColumn get bytesUploaded => integer()();
  TextColumn get testStatus => text()();
  TextColumn get serverUrl => text().nullable()();
}

/// Periodic usage snapshots of Android's cumulative counters.
@DataClassName('UsageSnapshotRow')
class UsageSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  /// UTC epoch millis.
  IntColumn get timestamp => integer()();
  IntColumn get wifiReceivedBytes => integer()();
  IntColumn get wifiSentBytes => integer()();
  IntColumn get mobileReceivedBytes => integer()();
  IntColumn get mobileSentBytes => integer()();
  IntColumn get totalReceivedBytes => integer()();
  IntColumn get totalSentBytes => integer()();
  TextColumn get dataSource => text()();
}
