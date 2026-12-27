import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../shared/models/connection_info.dart';
import '../shared/models/traffic_sample.dart';

/// Samples Android's cumulative traffic counters and derives live
/// download/upload rates (TECHNICAL_SPEC §4.2).
///
/// Rate formula:
///   downloadBps = (rxNow - rxPrev) * 8 / elapsedSeconds
///   uploadBps   = (txNow - txPrev) * 8 / elapsedSeconds
///
/// Counter resets (reboot, interface teardown) produce *negative*
/// deltas; those samples are reported with zero rates and the caller
/// is told the counters reset — never a negative or fabricated value.
class TrafficService {
  static const _channel = MethodChannel('datawatch/network');

  int? _lastRx;
  int? _lastTx;
  DateTime? _lastTs;
  bool _countersReset = false;

  /// Most recent raw cumulative counters, for callers that persist them.
  ({int rx, int tx, DateTime ts})? lastCounters;

  /// Whether the last computation saw a counter reset.
  bool get didReset => _countersReset;

  /// Read the current cumulative counters from Android.
  Future<TrafficCounters?> readCounters() async {
    try {
      final raw = await _channel.invokeMethod<String>('getTrafficCounters');
      final json = jsonDecode(raw!) as Map<String, Object?>;
      if (json['available'] != true) return null;
      return TrafficCounters(
        rxBytes: (json['rxBytes'] as num).toInt(),
        txBytes: (json['txBytes'] as num).toInt(),
        mobileRx: (json['mobileRx'] as num?)?.toInt() ?? 0,
        mobileTx: (json['mobileTx'] as num?)?.toInt() ?? 0,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          (json['timestamp'] as num).toInt(),
        ),
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Read counters and derive rates since the previous [sample] call.
  Future<TrafficSample?> sample({
    required ConnectionType connectionType,
  }) async {
    final counters = await readCounters();
    if (counters == null) return null;

    final now = counters.timestamp;
    double downBps = 0;
    double upBps = 0;
    int? elapsedMs;

    if (_lastRx != null && _lastTs != null) {
      final elapsed = now.difference(_lastTs!);
      elapsedMs = elapsed.inMilliseconds;
      final rxDelta = counters.rxBytes - _lastRx!;
      final txDelta = counters.txBytes - _lastTx!;

      if (rxDelta < 0 || txDelta < 0 || elapsed.inMilliseconds <= 0) {
        // Counter reset or clock anomaly: report zero, flag the reset.
        _countersReset = true;
      } else {
        _countersReset = false;
        final seconds = elapsed.inMilliseconds / 1000.0;
        downBps = (rxDelta * 8) / seconds;
        upBps = (txDelta * 8) / seconds;
      }
    } else {
      _countersReset = false;
    }

    _lastRx = counters.rxBytes;
    _lastTx = counters.txBytes;
    _lastTs = now;
    lastCounters = (rx: counters.rxBytes, tx: counters.txBytes, ts: now);

    return TrafficSample(
      timestamp: now,
      rxBytes: counters.rxBytes,
      txBytes: counters.txBytes,
      downloadBps: downBps,
      uploadBps: upBps,
      source: TrafficCounterSource.trafficStats,
      connectionType: connectionType,
      elapsedMs: elapsedMs,
    );
  }

  /// Forget the previous counters (e.g. after the process restarts or
  /// monitoring is resumed after a pause) so rates start fresh.
  void resetBaseline() {
    _lastRx = null;
    _lastTx = null;
    _lastTs = null;
  }
}

/// Raw Android cumulative counter reading.
class TrafficCounters {
  TrafficCounters({
    required this.rxBytes,
    required this.txBytes,
    required this.mobileRx,
    required this.mobileTx,
    required this.timestamp,
  });

  final int rxBytes;
  final int txBytes;
  final int mobileRx;
  final int mobileTx;
  final DateTime timestamp;
}
