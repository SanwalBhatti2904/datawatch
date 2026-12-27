# DataWatch architecture

## Application layers

- **Flutter UI** (`lib/features/`): dashboard, usage, speed test, reports,
  device information, and settings screens.
- **State** (`lib/features/dashboard/monitoring_provider.dart`): Riverpod
  controllers for live monitoring, settings, and today's saved usage.
- **Services** (`lib/services/`): Android connectivity and traffic access,
  usage snapshots and aggregation, Cloudflare speed tests, and reporting.
- **Persistence** (`lib/core/storage/`): Drift/SQLite database stored in the
  app's private documents directory. Settings, usage snapshots, and speed
  test history are local.
- **Android integration** (`android/app/src/main/kotlin/dev/datawatch/`):
  Kotlin platform-channel bridges, connectivity callback, optional
  foreground monitoring service, and home-screen widgets.

## Data flow

- `datawatch/network` exposes current connection info, `TrafficStats`
  counters, usage counters, and device information. Connectivity changes
  arrive through `datawatch/connectivity_events`.
- Flutter derives live rates from differences between counter readings; a
  first reading establishes a baseline.
- The dashboard periodically samples while visible. With Usage monitoring
  enabled, usage snapshots are persisted periodically (currently every five
  minutes). The Usage screen also reads current counters while open to show a
  live-today estimate; this live estimate is separate from saved history.
- `SpeedTestEngine` sends explicit HTTP requests to the Cloudflare speed-test
  endpoint. It measures HTTP request timing and bytes transferred; it does
  not call an ICMP ping or measure packet loss.
- `datawatch/notifications` requests notification permission and controls
  the user-started foreground monitor. `datawatch/widgets` publishes samples
  for Android home-screen widgets.

## Privacy and measurement boundaries

- No DataWatch backend, account, advertising, or analytics SDK is used.
- Measurements/settings remain in local SQLite unless the user exports or
  shares them.
- Traffic counters are device-wide and can reset on reboot. Wi-Fi usage is
  estimated as total minus mobile. Neither value is guaranteed to match a
  carrier bill.
- Missing native counters are represented as unavailable; the app does not
  invent a value.
