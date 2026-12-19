import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../map_location/presentation/providers/location_providers.dart';
import '../providers/surplus_providers.dart';
import '../widgets/listing_card.dart';

/// Surplus food on offer (everyone) or, with [mine], the signed-in provider's own listings.
class SurplusFeedPage extends ConsumerWidget {
  const SurplusFeedPage({super.key, this.mine = false});
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = mine ? myListingsProvider : availableSurplusProvider;
    final listings = ref.watch(provider);
    final role = ref.watch(sessionProvider).value?.role;
    final here = ref.watch(userLocationProvider).value?.point;
    final busy = ref.watch(listingActionsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(mine ? l.myListings : l.surplusTitle)),
      floatingActionButton: role != null && role.isProvider ? FloatingActionButton.extended(onPressed: () => context.push('/surplus/new'), icon: const Icon(Icons.add), label: Text(l.publishSurplus)) : null,
      body: listings.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(provider)),
        data: (items) => items.isEmpty
            ? EmptyView(message: l.listingEmpty)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final x = items[i];
                  final distance = here != null && x.point != null ? formatDistance(here.distanceTo(x.point!)) : null;
                  return ListingCard(
                    listing: x,
                    distanceText: distance,
                    trailing: mine && x.isAvailable(DateTime.now())
                        ? TextButton(
                            onPressed: busy
                                ? null
                                : () async {
                                    final result = await ref.read(listingActionsProvider.notifier).takeDown(x.id);
                                    if (!context.mounted) return;
                                    result.when(
                                      success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.listingTakenDown))),
                                      failure: (f) => showFailure(context, f),
                                    );
                                  },
                            child: Text(l.takeDown),
                          )
                        : null,
                  );
                },
              ),
      ),
    );
  }
}
