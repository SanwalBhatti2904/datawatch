# DataWatch architecture

## Application layers

- **Flutter UI** (`lib/features/`): dashboard, usage, speed test, reports,
  device information, and settings screens.
- **State** (`lib/features/dashboard/monitoring_provider.dart`): Riverpod
  controllers for live monitoring, settings, and today's saved usage.
- **Services** (`lib/services/`): Android connectivity and traffic access,
  usage snapshots and aggregation, Cloudflare speed tests, and reporting.
- **Persistence** (`lib/core/storage/`): Drift/SQLite database stored in the
  app-private `DataWatch` documents subdirectory. Settings, usage snapshots,
  and speed-test history are local. The Android service keeps its latest
  sample and baseline in app-private preferences.
- **Android integration** (`android/app/src/main/kotlin/dev/datawatch/`):
  Kotlin platform-channel bridges, connectivity callback, optional
  foreground monitoring service, and persistent notification.

## Data flow

- `datawatch/network` exposes current connection info, `TrafficStats`
  counters, usage counters, and device information. Connectivity changes
  arrive through `datawatch/connectivity_events`.
- Flutter derives live rates from differences between counter readings; a
  first reading establishes a baseline.
- The dashboard periodically samples while visible. With Usage monitoring
  enabled, snapshots are persisted periodically and on refresh. The
  foreground service samples device counters every 5–60 seconds (10 seconds
  by default), keeps its since-start-of-monitoring counters locally, and
  updates the notification. This service does not generate network traffic.
- `SpeedTestEngine` sends explicit HTTP requests to the Cloudflare speed-test
  endpoint. It measures HTTP request timing and bytes transferred; it does
  not call an ICMP ping or measure packet loss.
- `datawatch/notifications` requests Android notification permission and
  controls the foreground monitor. Live readings otherwise remain in the
  Flutter application.

## Privacy and measurement boundaries

- No DataWatch backend, account, advertising, or analytics SDK is used.
- Measurements/settings remain in local SQLite unless the user exports or
  shares them.
- Traffic counters are device-wide and can reset on reboot. Wi-Fi usage is
  estimated as total minus mobile. Neither value is guaranteed to match a
  carrier bill.
- Missing native counters are represented as unavailable; the app does not
  invent a value.
- TrafficStats access needs no special Usage Access permission. Android
  notification permission is needed for the persistent notification; no
  broad shared-storage access is requested because files stay app-private.
