import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../shared/models/connection_info.dart';
import '../shared/models/speed_test_record.dart';

/// A genuine internet speed-test engine (TECHNICAL_SPEC §4.3).
///
/// Provider: Cloudflare's publicly documented speed-test endpoints
/// (https://speed.cloudflare.com/__down?bytes=N and
/// https://speed.cloudflare.com/__up). These endpoints are operated for
/// exactly this purpose, are CORS-open, and don't require an API key.
/// The provider is isolated behind [SpeedTestServer] so it can be
/// swapped without touching measurement logic.
///
/// Latency is measured as HTTP request round-trip time to the same
/// endpoint (an HTTP request timing — honestly labeled 'HTTP' —
/// never described as ICMP ping).
///
/// All speeds are in bits per second; all byte counts are real.
class SpeedTestEngine {
  SpeedTestEngine({SpeedTestServer? server})
    : server = server ?? CloudflareSpeedTestServer();

  final SpeedTestServer server;

  SpeedTestState _state = SpeedTestState.idle;
  Completer<void>? _cancelRequested;
  final Set<HttpClient> _activeClients = {};

  bool get isRunning => _state != SpeedTestState.idle;

  /// Run a full test: connectivity check → latency → download → upload.
  ///
  /// Throws [SpeedTestException] for connectivity/protocol failures.
  /// [onStage] reports the current stage, [onProgress] reports
  /// per-chunk progress (0..1), [onLive] streams the running
  /// download/upload throughput.
  Future<SpeedTestResult> run({
    required ConnectionInfo connection,
    void Function(SpeedTestStage stage)? onStage,
    void Function(double progress)? onProgress,
    void Function(double liveBps)? onLive,
  }) async {
    if (isRunning) {
      throw SpeedTestException('A test is already running');
    }
    _state = SpeedTestState.running;
    _cancelRequested = Completer<void>();

    final startedAt = DateTime.now().toUtc();
    var bytesDownloaded = 0;
    var bytesUploaded = 0;

    try {
      // Stage 1: connectivity check (in-app, cheap).
      onStage?.call(SpeedTestStage.preparing);
      if (!connection.hasInternet) {
        throw SpeedTestException('No internet connection');
      }

      // Stage 2: latency (HTTP round trips).
      onStage?.call(SpeedTestStage.latency);
      final latency = await _measureLatency();

      // Stage 3: download throughput.
      onStage?.call(SpeedTestStage.download);
      final download = await _measureThroughput(
        isDownload: true,
        bytesAccumulator: (b) => bytesDownloaded += b,
        onProgress: onProgress,
        onLive: onLive,
      );

      // Stage 4: upload throughput.
      onStage?.call(SpeedTestStage.upload);
      final upload = await _measureThroughput(
        isDownload: false,
        bytesAccumulator: (b) => bytesUploaded += b,
        onProgress: onProgress,
        onLive: onLive,
      );

      // Stage 5: finalize.
      onStage?.call(SpeedTestStage.finalizing);
      final completedAt = DateTime.now().toUtc();

      return SpeedTestResult(
        startedAt: startedAt,
        completedAt: completedAt,
        networkType: connection.type.name,
        serverName: server.name,
        downloadBps: download.bps,
        uploadBps: upload.bps,
        latencyMs: latency.meanMs,
        jitterMs: latency.jitterMs,
        latencyMethod: 'HTTP',
        bytesDownloaded: bytesDownloaded,
        bytesUploaded: bytesUploaded,
        status: 'completed',
        serverUrl: server.baseUrl,
      );
    } on SpeedTestCancelled {
      final completedAt = DateTime.now().toUtc();
      return SpeedTestResult(
        startedAt: startedAt,
        completedAt: completedAt,
        networkType: connection.type.name,
        serverName: server.name,
        downloadBps: 0,
        uploadBps: 0,
        latencyMs: null,
        latencyMethod: null,
        bytesDownloaded: bytesDownloaded,
        bytesUploaded: bytesUploaded,
        status: 'cancelled',
        serverUrl: server.baseUrl,
      );
    } finally {
      _state = SpeedTestState.idle;
      _cancelRequested = null;
    }
  }

  /// Request cancellation of the running test.
  void cancel() {
    final completer = _cancelRequested;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
      for (final client in _activeClients.toList()) {
        client.close(force: true);
      }
    }
  }

  // -----------------------------------------------------------------
  // Latency: 6 HTTP HEAD requests, mean + jitter (std dev of samples).
  // -----------------------------------------------------------------

  Future<LatencyResult> _measureLatency() async {
    final samples = <double>[];
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    _activeClients.add(client);
    try {
      for (var i = 0; i < 6; i++) {
        _throwIfCancelled();
        final sw = Stopwatch()..start();
        final req = await client.headUrl(
          Uri.parse('${server.baseUrl}/__down?bytes=0'),
        );
        final res = await req.close();
        await res.drain<void>();
        sw.stop();
        samples.add(sw.elapsedMicroseconds / 1000.0);
      }
    } catch (e) {
      if (_wasCancelled) throw SpeedTestCancelled();
      throw SpeedTestException('Cannot reach test server: $e');
    } finally {
      _activeClients.remove(client);
      client.close(force: true);
    }
    final kept = samples.skip(1).toList(); // discard warm-up sample
    final mean = kept.reduce((a, b) => a + b) / kept.length;
    final variance =
        kept.map((s) => (s - mean) * (s - mean)).reduce((a, b) => a + b) /
        kept.length;
    return LatencyResult(meanMs: mean, jitterMs: sqrt(variance));
  }

  // -----------------------------------------------------------------
  // Throughput: parallel ranged GETs (download) or POSTs (upload) for a
  // fixed duration; measures bytes/time. Duration-bounded to avoid
  // unnecessarily large transfers (TECHNICAL_SPEC §4.3).
  // -----------------------------------------------------------------

  Future<ThroughputResult> _measureThroughput({
    required bool isDownload,
    required void Function(int) bytesAccumulator,
    void Function(double)? onProgress,
    void Function(double)? onLive,
  }) async {
    const duration = Duration(seconds: 8);
    const parallel = 4;
    final deadline = DateTime.now().add(duration);
    final sw = Stopwatch()..start();
    var stageBytes = 0;
    var lastLiveUpdate = DateTime.fromMillisecondsSinceEpoch(0);
    var deadlineReached = false;
    final deadlineTimer = Timer(duration, () {
      deadlineReached = true;
      sw.stop();
      for (final client in _activeClients.toList()) {
        client.close(force: true);
      }
    });

    void reportLiveSpeed() {
      final now = DateTime.now();
      if (now.difference(lastLiveUpdate) < const Duration(milliseconds: 200)) {
        return;
      }
      lastLiveUpdate = now;
      onLive?.call(_bpsFrom(stageBytes, sw));
    }

    Future<void> runOneStream() async {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 10);
      _activeClients.add(client);
      try {
        while (DateTime.now().isBefore(deadline)) {
          _throwIfCancelled();
          try {
            if (isDownload) {
              // 8 MiB per request; larger requests keep the pipe full on
              // fast links while bounding single-transfer size.
              final uri = Uri.parse(
                '${server.baseUrl}/__down?bytes=${8 * 1024 * 1024}',
              );
              final req = await client.getUrl(uri);
              final res = await req.close();
              await for (final data in res) {
                if (deadlineReached || DateTime.now().isAfter(deadline)) break;
                stageBytes += data.length;
                bytesAccumulator(data.length);
                reportLiveSpeed();
              }
            } else {
              final uri = Uri.parse('${server.baseUrl}/__up');
              final payload = _uploadPayload; // 1 MiB reusable buffer
              final req = await client.postUrl(uri);
              req.contentLength = payload.length;
              req.bufferOutput = false; // stream immediately, no buffering
              const slice = 64 * 1024;
              for (var off = 0; off < payload.length; off += slice) {
                _throwIfCancelled();
                final end = (off + slice < payload.length)
                    ? off + slice
                    : payload.length;
                req.add(Uint8List.sublistView(payload, off, end));
                await req.flush();
                if (deadlineReached || DateTime.now().isAfter(deadline)) break;
                final sent = end - off;
                stageBytes += sent;
                bytesAccumulator(sent);
                reportLiveSpeed();
              }
              await req.close();
            }
          } catch (e) {
            if (_wasCancelled) throw SpeedTestCancelled();
            if (!deadlineReached) rethrow;
          }
        }
      } finally {
        _activeClients.remove(client);
        client.close(force: true);
      }
    }

    final futures = List.generate(parallel, (_) => runOneStream());

    Timer? progressTimer;
    if (onProgress != null) {
      progressTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final fraction = sw.elapsed.inMilliseconds / duration.inMilliseconds;
        onProgress(fraction.clamp(0.0, 0.99));
      });
    }

    try {
      await Future.wait(futures);
    } catch (_) {
      for (final client in _activeClients.toList()) {
        client.close(force: true);
      }
      rethrow;
    } finally {
      progressTimer?.cancel();
      deadlineTimer.cancel();
    }

    if (sw.isRunning) sw.stop();
    onProgress?.call(1);
    final seconds = sw.elapsed.inMilliseconds / 1000.0;
    return ThroughputResult(
      bps: seconds <= 0 ? 0 : stageBytes * 8 / seconds,
      bytes: stageBytes,
      seconds: seconds,
    );
  }

  void _throwIfCancelled() {
    final c = _cancelRequested;
    if (c != null && c.isCompleted) {
      throw SpeedTestCancelled();
    }
  }

  bool get _wasCancelled => _cancelRequested?.isCompleted ?? false;

  double _bpsFrom(int bytes, Stopwatch sw) {
    final seconds = sw.elapsed.inMilliseconds / 1000.0;
    return seconds <= 0 ? 0 : bytes * 8 / seconds;
  }

  static final Uint8List _uploadPayload = Uint8List.fromList(
    List<int>.generate(
      1024 * 1024, // 1 MiB buffer reused for all upload POSTs
      (i) => 0x61 + (i % 26),
    ),
  );
}

/// Stage model shared with the UI (DESIGN_SPEC §7 testing stages).
enum SpeedTestStage {
  preparing('Preparing'),
  latency('Measuring latency'),
  download('Download test'),
  upload('Upload test'),
  finalizing('Finalizing results');

  const SpeedTestStage(this.label);
  final String label;
}

enum SpeedTestState { idle, running }

class LatencyResult {
  LatencyResult({required this.meanMs, required this.jitterMs});
  final double meanMs;
  final double jitterMs;
}

class ThroughputResult {
  ThroughputResult({
    required this.bps,
    required this.bytes,
    required this.seconds,
  });
  final double bps;
  final int bytes;
  final double seconds;
}

class SpeedTestException implements Exception {
  SpeedTestException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SpeedTestCancelled implements Exception {
  @override
  String toString() => 'Speed test cancelled';
}

/// Convenience result carrier; converted to [SpeedTestRecord] for storage.
class SpeedTestResult {
  SpeedTestResult({
    required this.startedAt,
    required this.completedAt,
    required this.networkType,
    required this.serverName,
    required this.downloadBps,
    required this.uploadBps,
    required this.latencyMs,
    required this.latencyMethod,
    required this.bytesDownloaded,
    required this.bytesUploaded,
    required this.status,
    required this.serverUrl,
    this.jitterMs,
  });

  final DateTime startedAt;
  final DateTime completedAt;
  final String networkType;
  final String serverName;
  final double downloadBps;
  final double uploadBps;
  final double? latencyMs;
  final double? jitterMs;
  final String? latencyMethod;
  final int bytesDownloaded;
  final int bytesUploaded;
  final String status;
  final String? serverUrl;

  SpeedTestRecord toRecord() => SpeedTestRecord(
    id: null,
    startedAt: startedAt,
    completedAt: completedAt,
    networkType: networkType,
    serverName: serverName,
    downloadBps: downloadBps,
    uploadBps: uploadBps,
    latencyMs: latencyMs,
    jitterMs: jitterMs,
    latencyMethod: latencyMethod,
    bytesDownloaded: bytesDownloaded,
    bytesUploaded: bytesUploaded,
    status: status,
    serverUrl: serverUrl,
  );
}

/// Provider abstraction so the endpoint can be replaced later
/// (TECHNICAL_SPEC §4.3 "keep the speed-test provider modular").
abstract class SpeedTestServer {
  String get name;
  String get baseUrl;
}

class CloudflareSpeedTestServer implements SpeedTestServer {
  @override
  String get name => 'Cloudflare';
  @override
  String get baseUrl => 'https://speed.cloudflare.com';
}
