import 'package:flutter/foundation.dart';

/// A completed speed-test result (TECHNICAL_SPEC §4.3, schema §5).
@immutable
class SpeedTestRecord {
  const SpeedTestRecord({
    required this.id,
    required this.startedAt,
    required this.completedAt,
    required this.networkType,
    required this.serverName,
    required this.downloadBps,
    required this.uploadBps,
    required this.latencyMs,
    required this.bytesDownloaded,
    required this.bytesUploaded,
    required this.status,
    this.jitterMs,
    this.packetLossPercent,
    this.latencyMethod,
    this.serverUrl,
  });

  final int? id;

  /// UTC timestamps as stored in the database.
  final DateTime startedAt;
  final DateTime completedAt;
  final String networkType; // 'wifi' | 'mobile' | ...
  final String serverName;
  final double downloadBps;
  final double uploadBps;
  final double? latencyMs;
  final double? jitterMs;
  final double? packetLossPercent;

  /// How latency was measured ('HTTP' — honest label; never called ICMP).
  final String? latencyMethod;
  final int bytesDownloaded;
  final int bytesUploaded;

  /// completed | failed | cancelled
  final String status;
  final String? serverUrl;

  bool get isCompleted => status == 'completed';

  Duration get duration => completedAt.difference(startedAt);

  /// Total data consumed by the test itself.
  int get totalBytes => bytesDownloaded + bytesUploaded;

  /// Download in Mbps for display.
  double get downloadMbps => downloadBps / 1e6;

  double get uploadMbps => uploadBps / 1e6;

  Map<String, Object?> toDbRow() => {
        'started_at': startedAt.millisecondsSinceEpoch,
        'completed_at': completedAt.millisecondsSinceEpoch,
        'network_type': networkType,
        'server_name': serverName,
        'download_bps': downloadBps,
        'upload_bps': uploadBps,
        'latency_ms': latencyMs,
        'jitter_ms': jitterMs,
        'packet_loss_percent': packetLossPercent,
        'latency_method': latencyMethod,
        'bytes_downloaded': bytesDownloaded,
        'bytes_uploaded': bytesUploaded,
        'test_status': status,
        'server_url': serverUrl,
      };
}
