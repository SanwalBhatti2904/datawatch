import 'package:flutter/foundation.dart';

/// One persisted usage snapshot (TECHNICAL_SPEC §5 UsageSnapshot).
@immutable
class UsageSnapshot {
  const UsageSnapshot({
    required this.id,
    required this.timestamp,
    required this.wifiRx,
    required this.wifiTx,
    required this.mobileRx,
    required this.mobileTx,
    required this.totalRx,
    required this.totalTx,
    required this.dataSource,
  });

  final int? id;
  final DateTime timestamp; // UTC

  /// Cumulative byte counters from TrafficStats/NetworkStatsManager.
  final int wifiRx;
  final int wifiTx;
  final int mobileRx;
  final int mobileTx;
  final int totalRx;
  final int totalTx;

  /// 'traffic_stats' or 'network_stats' or 'unavailable'.
  final String dataSource;

  int get totalAll => totalRx + totalTx;
}

/// Usage totals aggregated over a period (day/week/month/custom),
/// computed as the difference between the earliest and latest
/// cumulative counters in that window, split by transport.
@immutable
class UsagePeriod {
  const UsagePeriod({
    required this.wifiRx,
    required this.wifiTx,
    required this.mobileRx,
    required this.mobileTx,
    required this.sampleCount,
    required this.firstTimestamp,
    required this.lastTimestamp,
  });

  final int wifiRx;
  final int wifiTx;
  final int mobileRx;
  final int mobileTx;
  final int sampleCount;
  final DateTime? firstTimestamp;
  final DateTime? lastTimestamp;

  int get wifiTotal => wifiRx + wifiTx;
  int get mobileTotal => mobileRx + mobileTx;
  int get total => wifiTotal + mobileTotal;
  int get rxTotal => wifiRx + mobileRx;
  int get txTotal => wifiTx + mobileTx;

  bool get hasData => sampleCount > 1;

  /// Days with at least one snapshot, for honest reporting of
  /// missing-data periods.
  int get coveredDays => sampleCount > 0 ? 1 : 0;
}

/// One day's usage, used by charts and reports.
@immutable
class DailyUsage {
  const DailyUsage({
    required this.dayLocal,
    required this.wifiRx,
    required this.wifiTx,
    required this.mobileRx,
    required this.mobileTx,
    required this.hasData,
  });

  /// Local (not UTC) midnight of the day.
  final DateTime dayLocal;

  /// Deltas for that local day; zero when no snapshots exist for it.
  final int wifiRx;
  final int wifiTx;
  final int mobileRx;
  final int mobileTx;

  /// False when no snapshots were recorded that day — charts must
  /// render it as missing rather than a fake zero.
  final bool hasData;

  int get wifiTotal => wifiRx + wifiTx;
  int get mobileTotal => mobileRx + mobileTx;
  int get total => wifiTotal + mobileTotal;
}
