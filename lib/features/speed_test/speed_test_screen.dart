import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/colors.dart';
import '../../core/database_locator.dart';
import '../../core/utils/format.dart';
import '../../services/connectivity_service.dart';
import '../../services/speed_test_engine.dart';
import '../../shared/models/connection_info.dart';
import '../../shared/models/speed_test_record.dart';
import '../../shared/widgets/cards.dart';

/// Speed-test screen (DESIGN_SPEC §7): idle → stages → results.
class SpeedTestScreen extends ConsumerStatefulWidget {
  const SpeedTestScreen({super.key});

  @override
  ConsumerState<SpeedTestScreen> createState() => _SpeedTestScreenState();
}

enum _TestPhase { idle, running, done, failed }

class _SpeedTestScreenState extends ConsumerState<SpeedTestScreen> {
  final SpeedTestEngine _engine = SpeedTestEngine();
  _TestPhase _phase = _TestPhase.idle;

  SpeedTestStage? _stage;
  double _stageProgress = 0;
  double _liveBps = 0;
  String? _error;
  SpeedTestRecord? _result;

  static final _connectivity = ConnectivityService();

  Future<void> _startTest() async {
    if (_engine.isRunning) return; // prevent duplicate execution
    setState(() {
      _phase = _TestPhase.running;
      _stage = SpeedTestStage.preparing;
      _stageProgress = 0;
      _liveBps = 0;
      _error = null;
    });

    try {
      final connection = await _connectivity.current();
      final result = await _engine.run(
        connection: connection,
        onStage: (stage) {
          if (mounted) {
            setState(() {
              _stage = stage;
              _stageProgress = stage == SpeedTestStage.finalizing ? 1 : 0;
            });
          }
        },
        onProgress: (p) {
          if (mounted) setState(() => _stageProgress = p);
        },
        onLive: (bps) {
          if (mounted) setState(() => _liveBps = bps);
        },
      );
      // Persist locally (Phase 4 requirement: save results locally).
      await DatabaseLocator.db.insertSpeedTest(result.toRecord());
      if (mounted) {
        setState(() {
          _result = result.toRecord();
          _phase = result.status == 'completed'
              ? _TestPhase.done
              : _TestPhase.idle;
        });
      }
    } on SpeedTestException catch (e) {
      if (mounted) {
        setState(() {
          _phase = _TestPhase.failed;
          _error = e.message;
        });
      }
    } on SpeedTestCancelled {
      if (mounted) setState(() => _phase = _TestPhase.idle);
    } catch (e) {
      if (mounted) {
        setState(() {
          _phase = _TestPhase.failed;
          _error = 'Unexpected error: $e';
        });
      }
    }
  }

  void _cancel() => _engine.cancel();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Speed test',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Measures real download, upload and latency against Cloudflare’s public test endpoints. A full test transfers roughly 10–80 MB of data.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (_phase == _TestPhase.idle) ...[
              _ConnectionSummary(),
              const SizedBox(height: 24),
              _StartGauge(onStart: _startTest),
              const SizedBox(height: 24),
            ],
            if (_phase == _TestPhase.running) ...[
              _RunningCard(
                stage: _stage,
                progress: _stageProgress,
                liveBps: _liveBps,
                onCancel: _cancel,
              ),
            ],
            if (_phase == _TestPhase.failed)
              DwErrorState(
                message: _error ?? 'Test failed',
                onRetry: _startTest,
              ),
            if (_phase == _TestPhase.done && _result != null) ...[
              _ResultsCard(result: _result!),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _startTest,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Run again'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.go('/speed-test/history'),
                      icon: const Icon(Icons.history),
                      label: const Text('History'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConnectionSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ConnectionInfo>(
      future: ConnectivityService().current(),
      builder: (context, snap) {
        final conn = snap.data;
        return DwCard(
          child: Row(
            children: [
              Icon(
                conn?.hasInternet == true ? Icons.wifi : Icons.wifi_off,
                color: conn?.hasInternet == true
                    ? context.accent
                    : context.error,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  conn?.hasInternet == true
                      ? 'Current network: ${conn!.type.label} · ${conn.detail}'
                      : 'Not connected to the internet',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StartGauge extends StatelessWidget {
  const _StartGauge({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return DwCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    color: context.dividerColor,
                  ),
                ),
                Icon(Icons.speed, size: 48, color: context.accent),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow, size: 28),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text('Start Test', style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Test server: Cloudflare (speed.cloudflare.com)',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RunningCard extends StatelessWidget {
  const _RunningCard({
    required this.stage,
    required this.progress,
    required this.liveBps,
    required this.onCancel,
  });

  final SpeedTestStage? stage;
  final double progress;
  final double liveBps;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return DwCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            Format.speed(liveBps),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: context.accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stage?.label ?? 'Preparing',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: context.accent,
            backgroundColor: context.dividerColor,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCancel,
            icon: const Icon(Icons.close),
            label: const Text('Cancel test'),
          ),
        ],
      ),
    );
  }
}

class _ResultsCard extends StatelessWidget {
  const _ResultsCard({required this.result});

  final SpeedTestRecord result;

  @override
  Widget build(BuildContext context) {
    return DwCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _ResultMetric(
                  label: 'Download',
                  value: Format.speed(result.downloadBps),
                  color: context.downloadColor,
                  icon: Icons.arrow_downward,
                ),
              ),
              Container(width: 1, height: 64, color: context.dividerColor),
              Expanded(
                child: _ResultMetric(
                  label: 'Upload',
                  value: Format.speed(result.uploadBps),
                  color: context.uploadColor,
                  icon: Icons.arrow_upward,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: context.dividerColor),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _MetaItem(
                label: 'Latency',
                value: result.latencyMs != null
                    ? Format.latency(result.latencyMs!)
                    : '—',
                note: '(HTTP round-trip)',
              ),
              _MetaItem(
                label: 'Jitter',
                value: result.jitterMs != null
                    ? Format.latency(result.jitterMs!)
                    : '—',
              ),
              _MetaItem(
                label: 'Data used',
                value: Format.bytes(result.totalBytes),
              ),
              _MetaItem(
                label: 'Duration',
                value: '${result.duration.inSeconds}s',
              ),
              _MetaItem(label: 'Network', value: result.networkType),
              _MetaItem(label: 'Server', value: result.serverName),
              _MetaItem(
                label: 'When',
                value: Format.dateTime(result.completedAt),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        Text(
          note != null ? '$value $note' : value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}
