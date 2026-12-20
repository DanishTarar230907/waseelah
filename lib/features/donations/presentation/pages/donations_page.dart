import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/donation_offer.dart';
import '../../domain/entities/donation_state_machine.dart';
import '../providers/donation_providers.dart';
import '../widgets/donation_labels.dart';

/// Donors see the offers they made; candidates see the offers addressed to them (live).
class DonationsPage extends ConsumerWidget {
  const DonationsPage({super.key});

  Future<void> _respond(BuildContext context, WidgetRef ref, DonationOffer offer, DonationStatus to) async {
    final l = AppLocalizations.of(context);
    final result = await ref.read(donationActionsProvider.notifier).respond(offer, to);
    if (!context.mounted) return;
    result.when(success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.donationUpdated))), failure: (f) => showFailure(context, f));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(sessionProvider).value;
    final offers = ref.watch(myDonationsProvider);
    final busy = ref.watch(donationActionsProvider).isLoading;
    final isCandidate = profile?.role == UserRole.candidate;

    return Scaffold(
      appBar: AppBar(title: Text(isCandidate ? l.donationInbox : l.myDonations)),
      body: offers.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(myDonationsProvider)),
        data: (items) => items.isEmpty
            ? EmptyView(message: l.noDonations)
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final o = items[i];
                  final viewer = DonationStateMachine.viewerFor(userId: profile?.id ?? '', donorId: o.donorId, candidateId: o.candidateId);
                  final actions = DonationStateMachine.actionsFor(o.status, viewer);
                  final color = donationStatusColor(o.status);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(o.description, style: Theme.of(context).textTheme.titleMedium)),
                          Chip(label: Text(donationStatusLabel(l, o.status), style: TextStyle(color: color, fontSize: 12)), side: BorderSide(color: color.withValues(alpha: 0.5))),
                        ]),
                        Text(isCandidate ? l.donationFrom(o.donorName) : l.donationTo(o.candidateName), style: Theme.of(context).textTheme.bodySmall),
                        Text('${l.fieldQuantity}: ${o.quantity} · ${donationModeLabel(l, o.mode)} · ${formatDateTime(o.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
                        if (actions.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(spacing: 8, runSpacing: 6, children: [
                            for (final to in actions)
                              (to == DonationStatus.declined || to == DonationStatus.cancelled)
                                  ? OutlinedButton(onPressed: busy ? null : () => _respond(context, ref, o, to), child: Text(donationActionLabel(l, to)))
                                  : FilledButton(onPressed: busy ? null : () => _respond(context, ref, o, to), child: Text(donationActionLabel(l, to))),
                          ]),
                        ],
                      ]),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
