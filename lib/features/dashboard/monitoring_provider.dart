import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database_locator.dart';
import '../../core/storage/app_database.dart';
import '../../services/connectivity_service.dart';
import '../../services/notification_service.dart';
import '../../services/traffic_service.dart';
import '../../services/usage_service.dart';
import '../../shared/models/app_settings.dart';
import '../../shared/models/connection_info.dart';
import '../../shared/models/traffic_sample.dart';
import '../../shared/models/usage_models.dart';

/// A single live dashboard reading combining connectivity and rates.
class LiveReading {
  const LiveReading({
    required this.connection,
    required this.downloadBps,
    required this.uploadBps,
    required this.timestamp,
    required this.counterSource,
    this.ratesKnown = false,
    this.countersReset = false,
    this.error,
  });

  final ConnectionInfo connection;
  final double downloadBps;
  final double uploadBps;
  final DateTime timestamp;
  final TrafficCounterSource counterSource;
  final bool ratesKnown;
  final bool countersReset;
  final String? error;

  bool get isFresh =>
      timestamp.isAfter(DateTime.now().subtract(const Duration(seconds: 10)));
}

/// Orchestrates live monitoring: samples traffic counters at the
/// configured interval while the dashboard is visible, persists
/// periodic usage snapshots, and keeps widgets informed.
class MonitoringController extends AsyncNotifier<LiveReading?> {
  Timer? _timer;
  final TrafficService _traffic = TrafficService();
  final ConnectivityService _connectivity = ConnectivityService();
  late final UsageService _usage = UsageService(DatabaseLocator.db);
  final _widgets = WidgetUpdateService();

  DateTime _lastPersistTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastWidgetUpdate = DateTime.fromMillisecondsSinceEpoch(0);
  static const _persistInterval = Duration(minutes: 5);
  static const _widgetUpdateInterval = Duration(seconds: 10);
  bool _sampleInFlight = false;

  @override
  Future<LiveReading?> build() async {
    ref.onDispose(() {
      _timer?.cancel();
      _connectivity.dispose();
    });
    await _connectivity.start();
    return sample();
  }

  /// One sampling cycle.
  Future<LiveReading?> sample() async {
    ConnectionInfo? connection;
    try {
      connection = await _connectivity.current();
      final sampleResult = await _traffic.sample(
        connectionType: connection.type,
      );
      if (sampleResult == null) {
        return LiveReading(
          connection: connection,
          downloadBps: 0,
          uploadBps: 0,
          timestamp: DateTime.now(),
          counterSource: TrafficCounterSource.unavailable,
          error: 'Traffic counters unavailable on this device',
        );
      }

      // Persist usage only when the user enables monitoring.
      final now = DateTime.now();
      if (ref.read(settingsProvider).monitoringEnabled &&
          now.difference(_lastPersistTime) >= _persistInterval) {
        _lastPersistTime = now;
        final snapshot = await _usage.recordSnapshot();
        if (snapshot != null) {
          await ref.read(todayUsageProvider.notifier).refresh();
        }
      }

      if (now.difference(_lastWidgetUpdate) >= _widgetUpdateInterval) {
        _lastWidgetUpdate = now;
        await _widgets.publishSample(
          downBps: sampleResult.downloadBps,
          upBps: sampleResult.uploadBps,
          timestampMs: now.millisecondsSinceEpoch,
          paused: false,
          connectionLabel: connection.type.label,
        );
      }

      return LiveReading(
        connection: connection,
        downloadBps: sampleResult.downloadBps,
        uploadBps: sampleResult.uploadBps,
        timestamp: now,
        counterSource: sampleResult.source,
        ratesKnown: sampleResult.ratesKnown,
        countersReset: _traffic.didReset,
      );
    } on ConnectivityException catch (e) {
      return LiveReading(
        connection: ConnectionInfo(
          type: ConnectionType.unknown,
          isValidated: false,
          timestamp: DateTime.now(),
        ),
        downloadBps: 0,
        uploadBps: 0,
        timestamp: DateTime.now(),
        counterSource: TrafficCounterSource.unavailable,
        error: e.message,
      );
    } catch (e) {
      return LiveReading(
        connection:
            connection ??
            ConnectionInfo(
              type: ConnectionType.unknown,
              isValidated: false,
              timestamp: DateTime.now(),
            ),
        downloadBps: 0,
        uploadBps: 0,
        timestamp: DateTime.now(),
        counterSource: TrafficCounterSource.unavailable,
        error: 'Could not update dashboard data: $e',
      );
    }
  }

  /// Begin periodic sampling while the dashboard is visible.
  void startPeriodic(Duration interval) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) async {
      if (_sampleInFlight) return;
      _sampleInFlight = true;
      try {
        state = AsyncValue.data(await sample());
      } finally {
        _sampleInFlight = false;
      }
    });
  }

  Future<void> refresh() async {
    state = AsyncValue.data(await sample());
  }

  /// Stop sampling (dashboard hidden / app paused).
  void stopPeriodic() {
    _timer?.cancel();
    _timer = null;
  }

  /// Reset the traffic baseline (after resume from background).
  void resetBaseline() => _traffic.resetBaseline();
}

final monitoringProvider =
    AsyncNotifierProvider<MonitoringController, LiveReading?>(
      MonitoringController.new,
    );

/// Settings persisted in the local database.
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  final notifier = SettingsNotifier(DatabaseLocator.db);
  notifier.load();
  ref.onDispose(notifier.dispose);
  return notifier;
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._db) : super(AppSettings.defaults);

  final AppDatabase _db;
  int _revision = 0;

  Future<void> load() async {
    final revision = _revision;
    try {
      final settings = await _db.loadSettings();
      if (revision == _revision) state = settings;
    } catch (_) {
      // Fall back to defaults on a corrupt settings row.
      if (revision == _revision) state = AppSettings.defaults;
    }
  }

  Future<void> update(AppSettings settings) async {
    final previous = state;
    final revision = ++_revision;
    state = settings;
    try {
      await _db.saveSettings(settings);
    } catch (_) {
      if (revision == _revision) state = previous;
      rethrow;
    }
  }

  Future<void> deleteHistory() async {
    await _db.deleteAllUsageSnapshots();
    await _db.deleteAllSpeedTests();
  }
}

/// Today's usage provider (refreshed manually and by a timer).
final todayUsageProvider =
    StateNotifierProvider<TodayUsageNotifier, AsyncValue<UsagePeriod>>((ref) {
      final notifier = TodayUsageNotifier(DatabaseLocator.db);
      notifier.refresh();
      ref.onDispose(notifier.dispose);
      return notifier;
    });

class TodayUsageNotifier extends StateNotifier<AsyncValue<UsagePeriod>> {
  TodayUsageNotifier(this._db) : super(const AsyncValue.loading());

  final AppDatabase _db;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final usage = await UsageService(_db).todayUsage();
      state = AsyncValue.data(usage);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void markStale() {
    // Keep last value; UI shows timestamp.
  }
}
