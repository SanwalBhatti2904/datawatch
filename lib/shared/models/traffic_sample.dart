import 'package:flutter/foundation.dart';

import 'connection_info.dart';

/// One sample of Android's cumulative traffic counters plus the rates
/// derived from the previous sample (TECHNICAL_SPEC §4.2).
@immutable
class TrafficSample {
  const TrafficSample({
    required this.timestamp,
    required this.rxBytes,
    required this.txBytes,
    required this.downloadBps,
    required this.uploadBps,
    required this.source,
    required this.connectionType,
    this.elapsedMs,
  });

  final DateTime timestamp;

  /// Cumulative bytes received since boot (all interfaces).
  final int rxBytes;

  /// Cumulative bytes transmitted since boot (all interfaces).
  final int txBytes;

  /// Derived download/upload rates in bits per second (>= 0).
  final double downloadBps;
  final double uploadBps;

  /// Which Android counter produced rxBytes/txBytes.
  final TrafficCounterSource source;

  final ConnectionType connectionType;

  /// Milliseconds since previous sample used for the rate calculation;
  /// null on the first sample (rates unknown).
  final int? elapsedMs;

  bool get ratesKnown => elapsedMs != null;
}

/// Android APIs that can supply cumulative traffic counters.
enum TrafficCounterSource {
  /// TrafficStats.getTotalRxBytes/getTotalTxBytes — device-wide counters.
  trafficStats,

  /// NetworkStatsManager bucket for the current default network.
  networkStatsManager,

  /// No counter available (e.g. permission denied, counters disabled).
  unavailable,
}

/// One measured live-rate reading, already rate-limited and sanitized.
@immutable
class LiveRate {
  const LiveRate({
    required this.downloadBps,
    required this.uploadBps,
    required this.timestamp,
    required this.connectionType,
    required this.source,
    required this.isFresh,
  });

  final double downloadBps;
  final double uploadBps;
  final DateTime timestamp;
  final ConnectionType connectionType;
  final TrafficCounterSource source;

  /// False when the reading is older than the freshness threshold —
  /// the UI must then show it as stale rather than current.
  final bool isFresh;
}
