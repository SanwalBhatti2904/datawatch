import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database_locator.dart';
import '../../services/usage_service.dart';

/// Privacy data export: dumps usage snapshots as CSV via the share
/// sheet (TECHNICAL_SPEC §6 "Export and delete functionality").
Future<void> exportUsageCsv(BuildContext context) async {
  final service = UsageService(DatabaseLocator.db);
  final csv = await service.snapshotsCsv();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Export usage data (CSV)'),
      content: const Text(
        'Creates a CSV of all recorded usage snapshots and opens the '
        'share sheet. The file is created only on this device.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Export')),
      ],
    ),
  );
  if (confirmed != true) return;
  await Share.share(csv, subject: 'DataWatch usage export');
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Data exported')));
  }
}
