import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../requests/domain/entities/delivery_request.dart';
import '../../../requests/domain/entities/request_enums.dart';
import '../../domain/entities/offer.dart';
import '../providers/offer_providers.dart';
import 'make_offer_sheet.dart';
import 'offer_labels.dart';

/// Offers on a request: the owner can accept, a provider can make / withdraw theirs.
class OffersSection extends ConsumerWidget {
  const OffersSection({super.key, required this.request});
  final DeliveryRequest request;

  Future<void> _act(BuildContext context, Future<Result<void>> Function() run, String successText) async {
    final result = await run();
    if (!context.mounted) return;
    result.when(
      success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successText))),
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(sessionProvider).value;
    final offers = ref.watch(requestOffersProvider(request.id));
    final busy = ref.watch(offerActionsProvider).isLoading;
    final actions = ref.read(offerActionsProvider.notifier);

    final isOwner = profile?.id == request.candidateId;
    final isProvider = profile != null && profile.role.isProvider && profile.isApproved;
    final canOffer = request.status == RequestStatus.open || request.status == RequestStatus.offered;
    final list = offers.value ?? const <Offer>[];
    final myOffer = list.where((o) => o.providerId == profile?.id).firstOrNull;
    final showMake = isProvider && canOffer && (myOffer == null || !myOffer.isPending);

    // Nothing to show to uninvolved people while there are no visible offers.
    if (!isOwner && !isProvider && list.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 24),
      Text(l.offersTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      offers.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(requestOffersProvider(request.id))),
        data: (items) => items.isEmpty
            ? Text(l.noOffers, style: theme.textTheme.bodySmall)
            : Column(children: [
                for (final o in items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(o.providerName, style: theme.textTheme.titleSmall)),
                          Chip(label: Text(offerStatusLabel(l, o.status))),
                        ]),
                        if (o.message.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(o.message)),
                        if (o.eta != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text('${l.etaLabel}: ${formatDateTime(o.eta!)}', style: theme.textTheme.bodySmall)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, children: [
                          if (isOwner && o.isPending && request.status == RequestStatus.offered)
                            FilledButton(onPressed: busy ? null : () => _act(context, () => actions.accept(o.id), l.offerAccepted), child: Text(l.acceptOffer)),
                          if (o.providerId == profile?.id && o.isPending)
                            OutlinedButton(onPressed: busy ? null : () => _act(context, () => actions.withdraw(o.id), l.offerWithdrawn), child: Text(l.withdrawOffer)),
                        ]),
                      ]),
                    ),
                  ),
              ]),
      ),
      if (showMake) Padding(padding: const EdgeInsets.only(top: 8), child: FilledButton.icon(onPressed: () => showMakeOfferSheet(context, request.id), icon: const Icon(Icons.volunteer_activism), label: Text(l.makeOffer))),
    ]);
  }
}
