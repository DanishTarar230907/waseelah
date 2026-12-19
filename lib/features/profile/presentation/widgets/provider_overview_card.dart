import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../offers/domain/entities/offer.dart';
import '../../../offers/presentation/providers/offer_providers.dart';
import '../../../surplus_listings/presentation/providers/surplus_providers.dart';

/// Provider dashboard: live counters and shortcuts to publish surplus and manage offers.
class ProviderOverviewCard extends ConsumerWidget {
  const ProviderOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final offers = ref.watch(myOffersProvider).value ?? const <Offer>[];
    final listings = ref.watch(myListingsProvider).value ?? const [];
    final now = DateTime.now();
    final active = listings.where((x) => x.isAvailable(now)).length;
    final pending = offers.where((o) => o.status == OfferStatus.pending).length;
    final accepted = offers.where((o) => o.status == OfferStatus.accepted).length;

    Widget stat(String label, int value) => Expanded(
          child: Column(children: [
            Text('$value', style: Theme.of(context).textTheme.headlineSmall),
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ]),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.providerOverview, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(children: [stat(l.activeListings, active), stat(l.pendingOffers, pending), stat(l.acceptedOffers, accepted)]),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 8, children: [
            FilledButton.icon(onPressed: () => context.push('/surplus/new'), icon: const Icon(Icons.add), label: Text(l.publishSurplus)),
            OutlinedButton.icon(onPressed: () => context.push('/surplus/mine'), icon: const Icon(Icons.inventory_2_outlined), label: Text(l.myListings)),
            OutlinedButton.icon(onPressed: () => context.push('/offers'), icon: const Icon(Icons.volunteer_activism), label: Text(l.myOffers)),
          ]),
        ]),
      ),
    );
  }
}
