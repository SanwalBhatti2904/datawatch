import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:datawatch/services/speed_test_engine.dart';
import 'package:datawatch/shared/models/connection_info.dart';

void main() {
  test('cancellation closes in-flight throughput requests', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((request) async {
      final response = request.response;
      if (request.method == 'HEAD') {
        await response.close();
        return;
      }

      response.headers.contentLength = 8 * 1024 * 1024;
      response.bufferOutput = false;
      try {
        for (var i = 0; i < 128; i++) {
          response.add(List<int>.filled(64 * 1024, 1));
          await response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      } catch (_) {
        // The test cancels the client while the response body is streaming.
      } finally {
        try {
          await response.close();
        } catch (_) {
          // The client has already closed the connection.
        }
      }
    });
    addTearDown(() async {
      await serverSubscription.cancel();
      await server.close(force: true);
    });

    final engine = SpeedTestEngine(
      server: _TestSpeedTestServer('http://127.0.0.1:${server.port}'),
    );
    final run = engine.run(
      connection: ConnectionInfo(
        type: ConnectionType.wifi,
        isValidated: true,
        timestamp: DateTime.now(),
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 500));
    engine.cancel();
    final result = await run.timeout(const Duration(seconds: 2));

    expect(result.status, 'cancelled');
    expect(engine.isRunning, isFalse);
  });
}

class _TestSpeedTestServer implements SpeedTestServer {
  _TestSpeedTestServer(this.baseUrl);

  @override
  final String baseUrl;

  @override
  String get name => 'local test server';
}
