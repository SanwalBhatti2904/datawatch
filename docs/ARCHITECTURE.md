# DataWatch Architecture

## Layers
- **UI (Flutter)**: features/ screens watch Riverpod providers.
- **State**: `features/dashboard/monitoring_provider.dart` —
  MonitoringController (AsyncNotifier) samples traffic every 2 s while
  visible; SettingsNotifier persists AppSettings.
- **Services** (`services/`): ConnectivityService, TrafficService
  (rate = counter deltas / elapsed), UsageService (snapshot storage +
  period aggregation + reset handling), SpeedTestEngine (real HTTP
  throughput/latency), ReportService (aggregation, PDF, CSV).
- **Storage**: Drift + SQLite (`core/storage/`), UTC timestamps,
  local-timezone aggregation, settings in a single-row table.
- **Native (Kotlin)**: MethodChannels
  - `datawatch/network`: getConnectionInfo, getTrafficCounters, getUsage,
    getDeviceInfo, getBatteryPercent + connectivity EventChannel
  - `datawatch/notifications`: monitoring service start/stop, permission
  - `datawatch/widgets`: widget sample updates

## Measurement honesty
- Counter resets → zero-rate + flagged, never negative.
- Missing data shown as missing, never fabricated.
- Latency = HTTP RTT labeled 'HTTP'.
