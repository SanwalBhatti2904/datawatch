import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/format.dart';
import '../../shared/widgets/cards.dart';

/// Device information screen (TECHNICAL_SPEC §4.9): manufacturer,
/// model, Android version, RAM (when readable), battery, network.
/// No device identifiers beyond non-sensitive build fields.
class DeviceInfoScreen extends StatefulWidget {
  const DeviceInfoScreen({super.key});

  @override
  State<DeviceInfoScreen> createState() => _DeviceInfoScreenState();
}

class _DeviceInfoScreenState extends State<DeviceInfoScreen> {
  static const _channel = MethodChannel('datawatch/network');

  Map<String, Object?>? _device;
  int _battery = -2;
  Map<String, Object?>? _connection;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = jsonDecode(
          (await _channel.invokeMethod<String>('getDeviceInfo'))!) as Map<String, Object?>;
      final b = await _channel.invokeMethod<int>('getBatteryPercent') ?? -1;
      final c = jsonDecode(
          (await _channel.invokeMethod<String>('getConnectionInfo'))!) as Map<String, Object?>;
      if (mounted) {
        setState(() {
          _device = d;
          _battery = b;
          _connection = c;
        });
      }
    } on PlatformException {
      if (mounted) setState(() => _device = {});
    } on MissingPluginException {
      if (mounted) setState(() => _device = {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _device;
    return Scaffold(
      appBar: AppBar(title: const Text('Device information')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (d == null)
            const DwLoading(label: 'Reading device properties…')
          else ...[
            DwCard(
              child: Column(
                children: [
                  _Row('Manufacturer', d['manufacturer'] as String?),
                  _Row('Model', d['model'] as String?),
                  _Row('Android version', d['androidVersion'] as String?),
                  _Row('API level', d['sdkInt']?.toString()),
                  _Row(
                    'RAM total',
                    d['ramTotalBytes'] != null
                        ? Format.bytes((d['ramTotalBytes'] as num).toInt())
                        : 'unavailable',
                  ),
                  _Row(
                    'RAM available',
                    d['ramAvailableBytes'] != null
                        ? Format.bytes((d['ramAvailableBytes'] as num).toInt())
                        : 'unavailable',
                  ),
                  _Row(
                    'Battery',
                    _battery >= 0 ? '$_battery%' : 'unavailable',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DwSectionHeader('Current network'),
            DwCard(
              child: _connection == null
                  ? const Text('Reading…')
                  : Column(
                      children: [
                        _Row(
                            'Connection',
                            _connection!['type'] as String? ?? 'unknown'),
                        _Row(
                            'Validated',
                            (_connection!['isValidated'] as bool?) == true
                                ? 'yes'
                                : 'no'),
                        _Row(
                          'Link capacity (down/up)',
                          _connection!['linkDownBandwidthKbps'] != null
                              ? '${_connection!['linkDownBandwidthKbps']} / ${_connection!['linkUpBandwidthKbps']} kbps'
                              : 'unavailable',
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              'DataWatch avoids reading sensitive device identifiers. '
              'Only non-identifying build properties, memory and battery '
              'figures are shown.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value ?? '—',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}
