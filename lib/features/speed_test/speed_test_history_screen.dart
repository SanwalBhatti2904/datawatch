import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app/theme/colors.dart';
import '../../core/database_locator.dart';
import '../../core/utils/format.dart';
import '../../shared/models/speed_test_record.dart';
import '../../shared/widgets/cards.dart';

/// History of saved speed tests (DESIGN_SPEC §7 "View history").
class SpeedTestHistoryScreen extends StatelessWidget {
  const SpeedTestHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<SpeedTestRecord>>(
        future: DatabaseLocator.db.speedTestHistory(limit: 100),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return DwErrorState(message: 'Could not load history: ${snap.error}');
          }
          final tests = snap.data ?? const [];
          if (tests.isEmpty) {
            return DwEmptyState(
              icon: Icons.history,
              title: 'No speed tests yet',
              message:
                  'Your completed tests appear here. Results are stored only on this device.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: tests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final t = tests[i];
              return DwCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      t.networkType == 'wifi' ? Icons.wifi : Icons.cell_tower,
                      color: t.networkType == 'wifi'
                          ? context.accent
                          : context.uploadColor,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.status == 'completed'
                                ? '${Format.speed(t.downloadBps)} ↓ · ${Format.speed(t.uploadBps)} ↑'
                                : t.status == 'cancelled'
                                    ? 'Cancelled test'
                                    : 'Failed test',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${t.serverName} · ${t.networkType} · ${Format.dateTime(t.completedAt)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                          ),
                          if (t.latencyMs != null)
                            Text(
                              'Latency ${Format.latency(t.latencyMs!)}${t.jitterMs != null ? ' · jitter ${Format.latency(t.jitterMs!)}' : ''} · data ${Format.bytes(t.totalBytes)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
