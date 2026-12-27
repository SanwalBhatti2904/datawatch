import 'package:flutter/services.dart';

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

/// Pushes traffic samples to the home-screen widgets (Phase 7).
class WidgetUpdateService {
  static const _channel = MethodChannel('datawatch/widgets');

  Future<void> publishSample({
    required double downBps,
    required double upBps,
    required int timestampMs,
    required bool paused,
    required String connectionLabel,
  }) async {
    try {
      await _channel.invokeMethod('publishSample', {
        'downBps': downBps,
        'upBps': upBps,
        'timestamp': timestampMs,
        'paused': paused,
        'connectionLabel': connectionLabel,
      });
    } on PlatformException {
      // Widget update failed; non-fatal.
    } on MissingPluginException {
      // Non-Android host.
    }
  }

  Future<void> requestUpdate() async {
    try {
      await _channel.invokeMethod('requestUpdate');
    } on PlatformException {
      // Non-fatal.
    } on MissingPluginException {
      // Non-Android host.
    }
  }
}
