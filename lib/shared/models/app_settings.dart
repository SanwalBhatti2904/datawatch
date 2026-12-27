import 'package:flutter/foundation.dart';

/// User-configurable settings persisted in the app database
/// (TECHNICAL_SPEC §5 AppSettings).
@immutable
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.monitoringEnabled,
    required this.notificationEnabled,
    required this.samplingIntervalSeconds,
    required this.cycleStartDay,
    required this.dataAllowanceBytes,
    required this.warningThresholdPercent,
    required this.retentionDays,
    required this.displayUnits,
  });

  final String themeMode; // 'light' | 'dark' | 'system'
  final bool monitoringEnabled;

  /// Persistent notification monitor (foreground service).
  final bool notificationEnabled;

  /// Foreground sampling interval in seconds (dashboard 1–2 s,
  /// background slower — TECHNICAL_SPEC §8).
  final int samplingIntervalSeconds;

  /// Mobile billing-cycle start day (1–31).
  final int cycleStartDay;

  /// Monthly mobile data allowance in bytes; 0 = not configured.
  final int dataAllowanceBytes;

  /// Usage warning threshold percent (1–100).
  final int warningThresholdPercent;

  /// History retention in days.
  final int retentionDays;

  /// 'decimal' (MB/GB) or 'binary' (MiB/GiB).
  final String displayUnits;

  static const defaults = AppSettings(
    themeMode: 'system',
    monitoringEnabled: false,
    notificationEnabled: false,
    samplingIntervalSeconds: 2,
    cycleStartDay: 1,
    dataAllowanceBytes: 0,
    warningThresholdPercent: 80,
    retentionDays: 90,
    displayUnits: 'decimal',
  );

  AppSettings copyWith({
    String? themeMode,
    bool? monitoringEnabled,
    bool? notificationEnabled,
    int? samplingIntervalSeconds,
    int? cycleStartDay,
    int? dataAllowanceBytes,
    int? warningThresholdPercent,
    int? retentionDays,
    String? displayUnits,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
        notificationEnabled: notificationEnabled ?? this.notificationEnabled,
        samplingIntervalSeconds:
            samplingIntervalSeconds ?? this.samplingIntervalSeconds,
        cycleStartDay: cycleStartDay ?? this.cycleStartDay,
        dataAllowanceBytes: dataAllowanceBytes ?? this.dataAllowanceBytes,
        warningThresholdPercent:
            warningThresholdPercent ?? this.warningThresholdPercent,
        retentionDays: retentionDays ?? this.retentionDays,
        displayUnits: displayUnits ?? this.displayUnits,
      );

  Map<String, Object?> toDbRow() => {
        'id': 1,
        'theme': themeMode,
        'monitoring_enabled': monitoringEnabled ? 1 : 0,
        'notification_enabled': notificationEnabled ? 1 : 0,
        'sampling_interval': samplingIntervalSeconds,
        'data_cycle_start_day': cycleStartDay,
        'data_allowance': dataAllowanceBytes,
        'warning_threshold': warningThresholdPercent,
        'retention_days': retentionDays,
        'display_units': displayUnits,
      };

  factory AppSettings.fromDbRow(Map<String, Object?> row) => AppSettings(
        themeMode: row['theme'] as String? ?? 'system',
        monitoringEnabled: (row['monitoring_enabled'] as int? ?? 0) == 1,
        notificationEnabled: (row['notification_enabled'] as int? ?? 0) == 1,
        samplingIntervalSeconds: row['sampling_interval'] as int? ?? 2,
        cycleStartDay: row['data_cycle_start_day'] as int? ?? 1,
        dataAllowanceBytes: row['data_allowance'] as int? ?? 0,
        warningThresholdPercent: row['warning_threshold'] as int? ?? 80,
        retentionDays: row['retention_days'] as int? ?? 90,
        displayUnits: row['display_units'] as String? ?? 'decimal',
      );
}
