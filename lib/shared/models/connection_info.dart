import 'package:flutter/foundation.dart';

/// Network connection type reported by Android ConnectivityManager.
enum ConnectionType { none, wifi, mobile, ethernet, vpn, unknown }

extension ConnectionTypeX on ConnectionType {
  String get label => switch (this) {
        ConnectionType.none => 'No connection',
        ConnectionType.wifi => 'Wi-Fi',
        ConnectionType.mobile => 'Mobile data',
        ConnectionType.ethernet => 'Ethernet',
        ConnectionType.vpn => 'VPN',
        ConnectionType.unknown => 'Unknown',
      };

  bool get hasInternet => this != ConnectionType.none;
}

/// Overall connectivity state combining Android's NetworkCapabilities
/// with a real reachability check.
@immutable
class ConnectionInfo {
  const ConnectionInfo({
    required this.type,
    required this.isValidated,
    required this.timestamp,
    this.ssid,
    this.mobileIsMetered,
    this.linkDownBandwidthKbps,
    this.linkUpBandwidthKbps,
    this.cellularGeneration,
    this.wifiGeneration,
  });

  final ConnectionType type;

  /// Whether Android validated the network (captive portal check passed).
  final bool isValidated;

  final DateTime timestamp;
  final String? ssid;
  final bool? mobileIsMetered;

  /// Link bandwidth estimate from NetworkCapabilities, when available.
  final int? linkDownBandwidthKbps;
  final int? linkUpBandwidthKbps;

  /// e.g. "4G", "5G NR" — null when unavailable.
  final String? cellularGeneration;
  final String? wifiGeneration;

  bool get hasInternet => type.hasInternet;

  /// Human-readable network detail for the dashboard connection card.
  String get detail {
    if (!hasInternet) return 'Disconnected';
    final parts = <String>[];
    switch (type) {
      case ConnectionType.wifi:
        if (wifiGeneration != null) parts.add(wifiGeneration!);
        if (ssid != null && ssid!.isNotEmpty) parts.add(ssid!);
      case ConnectionType.mobile:
        if (cellularGeneration != null) parts.add(cellularGeneration!);
        if (mobileIsMetered == true) parts.add('metered');
      case ConnectionType.ethernet:
        parts.add('Ethernet');
      case ConnectionType.vpn:
        parts.add('VPN');
      case ConnectionType.none:
      case ConnectionType.unknown:
        break;
    }
    return parts.isEmpty ? type.label : parts.join(' · ');
  }

  Map<String, Object?> toJson() => {
        'type': type.name,
        'isValidated': isValidated,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'ssid': ssid,
        'mobileIsMetered': mobileIsMetered,
        'linkDownBandwidthKbps': linkDownBandwidthKbps,
        'linkUpBandwidthKbps': linkUpBandwidthKbps,
        'cellularGeneration': cellularGeneration,
        'wifiGeneration': wifiGeneration,
      };

  factory ConnectionInfo.fromJson(Map<String, Object?> json) => ConnectionInfo(
        type: ConnectionType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ConnectionType.unknown,
        ),
        isValidated: json['isValidated'] as bool? ?? false,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          json['timestamp'] as int? ?? 0,
        ),
        ssid: json['ssid'] as String?,
        mobileIsMetered: json['mobileIsMetered'] as bool?,
        linkDownBandwidthKbps: json['linkDownBandwidthKbps'] as int?,
        linkUpBandwidthKbps: json['linkUpBandwidthKbps'] as int?,
        cellularGeneration: json['cellularGeneration'] as String?,
        wifiGeneration: json['wifiGeneration'] as String?,
      );
}
