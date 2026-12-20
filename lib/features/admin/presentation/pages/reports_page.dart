import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../reports/domain/entities/report.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_labels.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final reports = ref.watch(adminReportsProvider);
    final busy = ref.watch(adminActionsProvider).isLoading;
    final actions = ref.read(adminActionsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l.reportsTitle)),
      body: reports.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminReportsProvider)),
        data: (list) => list.isEmpty
            ? EmptyView(message: l.noReports)
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final r = list[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(reportTargetLabel(l, r.target), style: Theme.of(context).textTheme.titleMedium)),
                          Chip(label: Text(reportStatusLabel(l, r.status))),
                        ]),
                        Text(r.reason),
                        const SizedBox(height: 4),
                        Text('${l.reportBy(r.reporterName)} · ${formatDateTime(r.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 6, children: [
                          if (r.target == ReportTarget.request) OutlinedButton(onPressed: () => context.push('/requests/${r.targetId}'), child: Text(l.openTarget)),
                          if (r.status == ReportStatus.open) ...[
                            FilledButton(
                              key: Key('review-${r.id}'),
                              onPressed: busy ? null : () => _resolve(context, actions, r, ReportStatus.reviewed, l),
                              child: Text(l.markReviewed),
                            ),
                            OutlinedButton(onPressed: busy ? null : () => _resolve(context, actions, r, ReportStatus.dismissed, l), child: Text(l.dismiss)),
                          ],
                        ]),
                      ]),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _resolve(BuildContext context, AdminActions actions, AdminReport report, ReportStatus status, AppLocalizations l) async {
    final result = await actions.resolve(report, status);
    if (!context.mounted) return;
    result.when(success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.reportUpdated))), failure: (f) => showFailure(context, f));
  }
}
