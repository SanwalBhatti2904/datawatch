import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:datawatch/core/storage/app_database.dart';
import 'package:datawatch/shared/models/speed_test_record.dart';
import 'package:datawatch/shared/models/usage_models.dart';

void main() {
  late AppDatabase db;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
  });

  test('settings round-trip', () async {
    await db.saveSettings(
      (await db.loadSettings()).copyWith(themeMode: 'dark'),
    );
    expect((await db.loadSettings()).themeMode, 'dark');
  });

  test('speed test insert + history', () async {
    await db.insertSpeedTest(
      SpeedTestRecord(
        id: null,
        startedAt: DateTime.utc(2026, 12, 1),
        completedAt: DateTime.utc(2026, 12, 1, 0, 1),
        networkType: 'wifi',
        serverName: 'Cloudflare',
        downloadBps: 40e6,
        uploadBps: 10e6,
        latencyMs: 20,
        bytesDownloaded: 30e6.toInt(),
        bytesUploaded: 5e6.toInt(),
        status: 'completed',
      ),
    );
    final history = await db.speedTestHistory();
    expect(history.length, 1);
    expect(history.first.downloadBps, 40e6);
    expect(history.first.isCompleted, true);
  });

  test('usage snapshots + period query', () async {
    await db.insertUsageSnapshot(
      UsageSnapshot(
        id: null,
        timestamp: DateTime.utc(2026, 12, 20),
        wifiRx: 100,
        wifiTx: 50,
        mobileRx: 200,
        mobileTx: 100,
        totalRx: 300,
        totalTx: 150,
        dataSource: 'traffic_stats',
      ),
    );
    await db.insertUsageSnapshot(
      UsageSnapshot(
        id: null,
        timestamp: DateTime.utc(2026, 12, 21),
        wifiRx: 1100,
        wifiTx: 150,
        mobileRx: 1200,
        mobileTx: 600,
        totalRx: 2300,
        totalTx: 750,
        dataSource: 'traffic_stats',
      ),
    );
    final snaps = await db.snapshotsBetween(
      DateTime.utc(2026, 12, 20).millisecondsSinceEpoch,
      DateTime.utc(2026, 12, 22).millisecondsSinceEpoch,
    );
    expect(snaps.length, 2);
  });
}
