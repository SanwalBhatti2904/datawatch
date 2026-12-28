import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

enum NotificationPermissionStatus { granted, denied, settingsRequired }

/// Controls the native monitoring foreground service and reports
/// notification permission state (TECHNICAL_SPEC §4.8).
class NotificationMonitorService {
  static const _channel = MethodChannel('datawatch/notifications');

  /// Whether notifications are currently permitted (POST_NOTIFICATIONS).
  Future<bool> notificationsEnabled() async {
    try {
      return await _channel.invokeMethod<bool>('areNotificationsEnabled') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> isStartupSetupPending() async {
    try {
      return await _channel.invokeMethod<bool>('isStartupSetupPending') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> completeStartupSetup() async {
    try {
      await _channel.invokeMethod<bool>('completeStartupSetup');
    } on PlatformException {
      // Local preference is best effort; monitoring can still be controlled in Settings.
    } on MissingPluginException {
      // Non-Android host.
    }
  }

  /// Requests Android's notification permission on Android 13 and newer.
  Future<NotificationPermissionStatus> requestPermission() async {
    final status = await _channel.invokeMethod<String>('requestPermission');
    return switch (status) {
      'granted' => NotificationPermissionStatus.granted,
      'denied' => NotificationPermissionStatus.denied,
      'settings_required' => NotificationPermissionStatus.settingsRequired,
      _ => throw StateError('Unknown notification permission result: $status'),
    };
  }

  Future<void> openNotificationSettings() async {
    try {
      await _channel.invokeMethod<bool>('openNotificationSettings');
    } on PlatformException {
      // Settings unavailable on this OEM.
    } on MissingPluginException {
      // Non-Android host.
    }
  }

  /// Start the persistent monitoring service (user action only).
  Future<bool> startMonitoring({required int intervalMs}) async {
    try {
      return await _channel.invokeMethod<bool>('startMonitoring', {
            'intervalMs': intervalMs,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Stop the monitoring service.
  Future<bool> stopMonitoring() async {
    try {
      return await _channel.invokeMethod<bool>('stopMonitoring') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> isRunning() async {
    try {
      return await _channel.invokeMethod<bool>('isMonitoringRunning') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

Future<bool> ensureMonitoringNotificationPermission(
  BuildContext context,
  NotificationMonitorService service,
) async {
  if (await service.notificationsEnabled()) return true;
  if (!context.mounted) return false;
  final continueToSystemPrompt =
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Allow background monitoring?'),
          content: const Text(
            'Android requires notification permission for DataWatch’s ongoing '
            'background monitor. It shows live traffic rates and usage. '
            'Network counters are read locally; DataWatch does not create test traffic.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ) ??
      false;
  if (!continueToSystemPrompt || !context.mounted) return false;
  final permission = await service.requestPermission();
  if (permission == NotificationPermissionStatus.granted) {
    return service.notificationsEnabled();
  }
  if (permission == NotificationPermissionStatus.settingsRequired &&
      context.mounted) {
    final openSettings =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Notifications are disabled'),
            content: const Text(
              'Enable notifications for DataWatch in Android app settings, '
              'then turn on monitoring again.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        ) ??
        false;
    if (openSettings) await service.openNotificationSettings();
  }
  return false;
}
