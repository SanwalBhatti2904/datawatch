import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/storage/app_database.dart';
import '../shared/models/usage_models.dart';

/// Reads per-transport cumulative usage from Android and persists
/// periodic snapshots (TECHNICAL_SPEC §4.4).
///
/// Wi-Fi vs mobile split uses TrafficStats mobile counters; Wi-Fi is
/// derived as total − mobile. Both counters reset on reboot; deltas are
/// computed only between consecutive monotonic readings.
class UsageService {
  static const _channel = MethodChannel('datawatch/network');

  final AppDatabase _db;

  UsageService(this._db);

  /// Current cumulative usage split, or null when counters are
  /// unavailable (older devices, OEM restrictions).
  Future<UsageSnapshot?> readCurrent() async =>
      (await readLiveReading())?.snapshot;

  Future<UsageReading?> readLiveReading() async {
    try {
      final raw = await _channel.invokeMethod<String>('getUsage');
      final json = jsonDecode(raw!) as Map<String, Object?>;
      if (json['available'] != true) return null;
      final snapshot = UsageSnapshot(
        id: null,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          (json['timestamp'] as num).toInt(),
        ),
        wifiRx: (json['wifiRx'] as num).toInt(),
        wifiTx: (json['wifiTx'] as num).toInt(),
        mobileRx: (json['mobileRx'] as num).toInt(),
        mobileTx: (json['mobileTx'] as num).toInt(),
        totalRx: (json['totalRx'] as num).toInt(),
        totalTx: (json['totalTx'] as num).toInt(),
        dataSource: json['dataSource'] as String? ?? 'traffic_stats',
      );
      final totals = json['monitoringAvailable'] == true
          ? MonitoringUsageTotals(
              receivedBytes: (json['monitoringRx'] as num).toInt(),
              sentBytes: (json['monitoringTx'] as num).toInt(),
              wifiBytes: (json['monitoringWifi'] as num).toInt(),
              mobileBytes: (json['monitoringMobile'] as num).toInt(),
              since: DateTime.fromMillisecondsSinceEpoch(
                (json['monitoringSince'] as num).toInt(),
              ),
              isRunning: json['monitoringRunning'] == true,
            )
          : null;
      return UsageReading(snapshot: snapshot, monitoringTotals: totals);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Persist one snapshot of the current counters.
  Future<UsageSnapshot?> recordSnapshot() async {
    final snap = await readCurrent();
    if (snap == null) return null;
    await _db.insertUsageSnapshot(snap);
    return snap;
  }

  /// Usage deltas between [start] and [end] (local dates), computed
  /// from stored snapshots. Counter resets between snapshots are
  /// handled by [UsageMath.periodFromSnapshots].
  Future<UsagePeriod> periodUsage(
    DateTime startLocal,
    DateTime endLocal,
  ) async {
    final startMs = startLocal.toUtc().millisecondsSinceEpoch;
    final endMs = endLocal.toUtc().millisecondsSinceEpoch;
    final before = await _db.snapshotAtOrBefore(startMs);
    final inRange = await _db.snapshotsBetween(startMs, endMs);
    return UsageMath.periodFromSnapshots(before, inRange);
  }

  /// Today's usage (local midnight → now).
  Future<UsagePeriod> todayUsage() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    return periodUsage(midnight, now.add(const Duration(minutes: 1)));
  }

  /// Daily usage for the last [days] days (local days), including
  /// days with no data (hasData=false).
  Future<List<DailyUsage>> dailyUsage(int days) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <DailyUsage>[];
    for (var i = days - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final next = day.add(const Duration(days: 1));
      final period = await periodUsage(day, next);
      result.add(
        DailyUsage(
          dayLocal: day,
          wifiRx: period.wifiRx,
          wifiTx: period.wifiTx,
          mobileRx: period.mobileRx,
          mobileTx: period.mobileTx,
          hasData: period.sampleCount > 0,
        ),
      );
    }
    return result;
  }

  /// Export all snapshots as CSV (privacy export, TECHNICAL_SPEC §6).
  Future<String> snapshotsCsv() async {
    final all = await _db.snapshotsBetween(0, 9223372036854775807);
    final buf = StringBuffer(
      'timestamp_utc,wifi_rx,wifi_tx,mobile_rx,'
      'mobile_tx,total_rx,total_tx,data_source\n',
    );
    for (final s in all) {
      buf.writeln(
        '${s.timestamp.toUtc().toIso8601String()},'
        '${s.wifiRx},${s.wifiTx},${s.mobileRx},${s.mobileTx},'
        '${s.totalRx},${s.totalTx},${s.dataSource}',
      );
    }
    return buf.toString();
  }
}

class UsageReading {
  const UsageReading({required this.snapshot, this.monitoringTotals});

  final UsageSnapshot snapshot;
  final MonitoringUsageTotals? monitoringTotals;
}

class MonitoringUsageTotals {
  const MonitoringUsageTotals({
    required this.receivedBytes,
    required this.sentBytes,
    required this.wifiBytes,
    required this.mobileBytes,
    required this.since,
    required this.isRunning,
  });

  final int receivedBytes;
  final int sentBytes;
  final int wifiBytes;
  final int mobileBytes;
  final DateTime since;
  final bool isRunning;
}

/// Pure computation helpers (unit-tested in test/unit/usage_math_test.dart).
class UsageMath {
  /// Aggregate a period from an anchor snapshot (at/before start) and
  /// the snapshots inside the window. Handles resets: any decreasing
  /// counter zeroes the affected component's contribution rather than
  /// producing a negative number.
  static UsagePeriod periodFromSnapshots(
    UsageSnapshot? before,
    List<UsageSnapshot> inside,
  ) {
    final first = (before == null && inside.isEmpty)
        ? null
        : (before ?? inside.first);
    final last = inside.isEmpty ? before : inside.last;
    if (first == null || last == null) {
      return UsagePeriod(
        wifiRx: 0,
        wifiTx: 0,
        mobileRx: 0,
        mobileTx: 0,
        sampleCount: inside.length,
        firstTimestamp: null,
        lastTimestamp: null,
      );
    }

    int wifiRx = _delta(first.wifiRx, last.wifiRx);
    int wifiTx = _delta(first.wifiTx, last.wifiTx);
    int mobileRx = _delta(first.mobileRx, last.mobileRx);
    int mobileTx = _delta(first.mobileTx, last.mobileTx);

    return UsagePeriod(
      wifiRx: wifiRx,
      wifiTx: wifiTx,
      mobileRx: mobileRx,
      mobileTx: mobileTx,
      sampleCount: inside.length,
      firstTimestamp: first.timestamp,
      lastTimestamp: last.timestamp,
    );
  }

  /// Delta clamped at zero (counter reset protection).
  static int _delta(int from, int to) {
    if (to < from) return 0; // reset: report 0 additional for this window
    return to - from;
  }

  /// Billing-cycle window in local dates given a start day
  /// (e.g. day 21 → from the 21st of the previous/ current month).
  static (DateTime, DateTime) billingCycle(DateTime now, int startDay) {
    final d = startDay.clamp(1, 31);
    DateTime cycleStart;
    if (now.day >= d) {
      cycleStart = DateTime(now.year, now.month, d);
    } else {
      final prevMonth = DateTime(now.year, now.month, 0);
      cycleStart = DateTime(prevMonth.year, prevMonth.month, d);
    }
    final cycleEnd = DateTime(cycleStart.year, cycleStart.month + 1, d);
    return (cycleStart, cycleEnd);
  }
}
