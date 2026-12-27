import 'package:flutter_test/flutter_test.dart';
import 'package:datawatch/services/usage_service.dart';
import 'package:datawatch/shared/models/usage_models.dart';

void main() {
  group('UsageMath.periodFromSnapshots', () {
    final s1 = UsageSnapshot(
        id: 1, timestamp: DateTime.utc(2026, 12, 20),
        wifiRx: 100, wifiTx: 50, mobileRx: 200, mobileTx: 100,
        totalRx: 300, totalTx: 150, dataSource: 'traffic_stats');
    final s2 = UsageSnapshot(
        id: 2, timestamp: DateTime.utc(2026, 12, 21),
        wifiRx: 1100, wifiTx: 150, mobileRx: 1200, mobileTx: 600,
        totalRx: 2300, totalTx: 750, dataSource: 'traffic_stats');

    test('deltas between snapshots', () {
      final p = UsageMath.periodFromSnapshots(s1, [s2]);
      expect(p.wifiRx, 1000);
      expect(p.wifiTx, 100);
      expect(p.mobileRx, 1000);
      expect(p.mobileTx, 500);
      expect(p.total, 2600);
    });

    test('counter reset yields zero, not negative', () {
      final reset = UsageSnapshot(
          id: 3, timestamp: DateTime.utc(2026, 12, 22),
          wifiRx: 5, wifiTx: 2, mobileRx: 0, mobileTx: 0,
          totalRx: 5, totalTx: 2, dataSource: 'traffic_stats');
      final p = UsageMath.periodFromSnapshots(s2, [reset]);
      expect(p.wifiRx, 0);
      expect(p.mobileRx, 0);
    });

    test('empty window returns zeros', () {
      final p = UsageMath.periodFromSnapshots(null, []);
      expect(p.total, 0);
      expect(p.sampleCount, 0);
    });
  });

  group('UsageMath.billingCycle', () {
    test('same-month start day', () {
      final (start, end) = UsageMath.billingCycle(DateTime(2026, 12, 15), 1);
      expect(start, DateTime(2026, 12, 1));
      expect(end, DateTime(2027, 1, 1));
    });

    test('previous-month start day', () {
      final (start, _) = UsageMath.billingCycle(DateTime(2026, 12, 3), 21);
      expect(start, DateTime(2026, 11, 21));
    });
  });
}
