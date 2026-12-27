import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../shared/models/connection_info.dart';

/// Service exposing Android connectivity state and events
/// (TECHNICAL_SPEC §4.1, §4.2) via the `datawatch/network` channel.
class ConnectivityService {
  static const _methodChannel = MethodChannel('datawatch/network');
  static const _eventChannel = EventChannel('datawatch/connectivity_events');

  final _controller = StreamController<ConnectionInfo>.broadcast();
  StreamSubscription? _nativeEvents;

  /// Stream of connection updates: emits on start and on every
  /// Android connectivity change.
  Stream<ConnectionInfo> get stream => _controller.stream;

  /// One-shot current state.
  Future<ConnectionInfo> current() async {
    try {
      final raw = await _methodChannel.invokeMethod<String>('getConnectionInfo');
      return ConnectionInfo.fromJson(
        jsonDecode(raw!) as Map<String, Object?>,
      );
    } on PlatformException catch (e) {
      throw ConnectivityException('Connectivity unavailable: ${e.message}');
    } on MissingPluginException {
      throw ConnectivityException(
          'Running on a non-Android host; connectivity is unavailable');
    }
  }

  /// Start listening to native connectivity events.
  Future<void> start() async {
    if (_nativeEvents != null) return;
    try {
      _nativeEvents = _eventChannel
          .receiveBroadcastStream()
          .listen(_onNativeEvent, onError: _onNativeError);
    } on PlatformException {
      // Events unavailable (e.g. host without the channel): stream just
      // stays silent; polling callers fall back to current().
    }
  }

  Future<void> stop() async {
    await _nativeEvents?.cancel();
    _nativeEvents = null;
  }

  void _onNativeEvent(Object? raw) {
    if (raw is String) {
      try {
        final json = jsonDecode(raw) as Map<String, Object?>;
        _controller.add(ConnectionInfo.fromJson(json));
      } on FormatException {
        // Malformed native payload: drop it rather than crash.
      }
    }
  }

  void _onNativeError(Object error) {
    _controller.addError(
        ConnectivityException('Connectivity event error: $error'));
  }

  void dispose() {
    _nativeEvents?.cancel();
    _nativeEvents = null;
    _controller.close();
  }
}

class ConnectivityException implements Exception {
  ConnectivityException(this.message);
  final String message;

  @override
  String toString() => message;
}
