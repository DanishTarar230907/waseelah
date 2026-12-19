import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../surplus_listings/presentation/providers/surplus_providers.dart';
import '../../domain/entities/new_offer.dart';
import '../providers/offer_providers.dart';

/// Bottom sheet where a provider offers to fulfil a request, optionally from one of their active surplus listings.
Future<void> showMakeOfferSheet(BuildContext context, String requestId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom), child: _MakeOfferForm(requestId: requestId)),
    );

class _MakeOfferForm extends ConsumerStatefulWidget {
  const _MakeOfferForm({required this.requestId});
  final String requestId;
  @override
  ConsumerState<_MakeOfferForm> createState() => _MakeOfferFormState();
}

class _MakeOfferFormState extends ConsumerState<_MakeOfferForm> {
  final _message = TextEditingController();
  Duration? _eta;
  String? _listingId;

  static const _etaChoices = [Duration(hours: 1), Duration(hours: 2), Duration(hours: 4), Duration(hours: 24)];

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final offer = NewOffer(requestId: widget.requestId, message: _message.text, eta: _eta == null ? null : DateTime.now().add(_eta!), listingId: _listingId);
    final result = await ref.read(offerActionsProvider.notifier).make(offer);
    if (!mounted) return;
    result.when(
      success: (_) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.offerSent)));
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(offerActionsProvider).isLoading;
    final mine = (ref.watch(myListingsProvider).value ?? const []).where((x) => x.isAvailable(DateTime.now())).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.makeOffer, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(controller: _message, maxLines: 3, maxLength: NewOffer.maxMessage, decoration: InputDecoration(labelText: l.offerMessage)),
        const SizedBox(height: 8),
        Text(l.offerEta, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          ChoiceChip(label: Text(l.offerEtaNone), selected: _eta == null, onSelected: (_) => setState(() => _eta = null)),
          for (final d in _etaChoices)
            ChoiceChip(label: Text(d.inHours == 24 ? l.tomorrow : l.inHours(d.inHours)), selected: _eta == d, onSelected: (_) => setState(() => _eta = d)),
        ]),
        if (mine.isNotEmpty) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: _listingId,
            decoration: InputDecoration(labelText: l.offerFromListing),
            items: [DropdownMenuItem<String?>(value: null, child: Text(l.offerNoListing)), for (final x in mine) DropdownMenuItem<String?>(value: x.id, child: Text('${x.productName} (${x.quantity} ${x.unit})'))],
            onChanged: (v) => setState(() => _listingId = v),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: BusyButton(label: l.sendOffer, busy: busy, onPressed: _send)),
      ]),
    );
  }
}
