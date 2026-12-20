import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/admin_providers.dart';

/// Admin dashboard: platform numbers and shortcuts to the queues.
class AdminOverviewCard extends ConsumerWidget {
  const AdminOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final stats = ref.watch(adminStatsProvider);
    final theme = Theme.of(context);

    Widget tile(String label, int value, {VoidCallback? onTap, bool highlight = false}) => SizedBox(
          width: 150,
          child: Card(
            color: highlight && value > 0 ? theme.colorScheme.errorContainer : null,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$value', style: theme.textTheme.headlineMedium), Text(label, style: theme.textTheme.bodySmall)]),
              ),
            ),
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.adminOverview, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      stats.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminStatsProvider)),
        data: (s) => Wrap(spacing: 4, runSpacing: 4, children: [
          tile(l.statPending, s.pendingVerifications, onTap: () => context.push('/admin/verifications'), highlight: true),
          tile(l.statOpenReports, s.openReports, onTap: () => context.push('/admin/reports'), highlight: true),
          tile(l.statOpenRequests, s.openRequests, onTap: () => context.push('/requests')),
          tile(l.statDistributed, s.distributedRequests),
          tile(l.statPeopleServed, s.peopleServed),
          tile(l.statActiveListings, s.activeListings, onTap: () => context.push('/surplus')),
        ]),
      ),
      const SizedBox(height: 8),
      Card(child: ListTile(leading: const Icon(Icons.verified_user_outlined), title: Text(l.verificationQueue), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/admin/verifications'))),
      Card(child: ListTile(leading: const Icon(Icons.people_outline), title: Text(l.allUsers), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/admin/users'))),
      Card(child: ListTile(leading: const Icon(Icons.flag_outlined), title: Text(l.reportsTitle), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/admin/reports'))),
    ]);
  }
}
