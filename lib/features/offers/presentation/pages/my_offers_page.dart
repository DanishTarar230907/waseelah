import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/offer_providers.dart';
import '../widgets/offer_labels.dart';

/// A provider's offers across all requests, newest first.
class MyOffersPage extends ConsumerWidget {
  const MyOffersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final offers = ref.watch(myOffersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.myOffers)),
      body: offers.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(myOffersProvider)),
        data: (items) => items.isEmpty
            ? EmptyView(message: l.noMyOffers)
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final o = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(o.requestTitle),
                      subtitle: Text('${offerStatusLabel(l, o.status)} · ${formatDateTime(o.createdAt)}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/requests/${o.requestId}'),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
