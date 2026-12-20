import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/donation_offer.dart';
import '../../domain/entities/new_donation_offer.dart';
import '../providers/donation_providers.dart';
import 'donation_labels.dart';

/// Bottom sheet where a donor offers goods directly to a candidate.
Future<void> showDonationSheet(BuildContext context, {required String candidateId, required String candidateName}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom), child: _DonationForm(candidateId: candidateId, candidateName: candidateName)),
    );

class _DonationForm extends ConsumerStatefulWidget {
  const _DonationForm({required this.candidateId, required this.candidateName});
  final String candidateId;
  final String candidateName;
  @override
  ConsumerState<_DonationForm> createState() => _DonationFormState();
}

class _DonationFormState extends ConsumerState<_DonationForm> {
  final _description = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  DonationMode _mode = DonationMode.pickup;

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final offer = NewDonationOffer(candidateId: widget.candidateId, description: _description.text, quantity: int.tryParse(_quantity.text.trim()) ?? 0, mode: _mode);
    final result = await ref.read(donationActionsProvider.notifier).create(offer);
    if (!mounted) return;
    result.when(
      success: (_) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.donationSent)));
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(donationActionsProvider).isLoading;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.offerDonation, style: Theme.of(context).textTheme.titleLarge),
        Text(l.donationTo(widget.candidateName), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        TextField(controller: _description, key: const Key('donation-description'), maxLines: 2, maxLength: NewDonationOffer.maxDescription, decoration: InputDecoration(labelText: l.donationDescription)),
        TextField(controller: _quantity, key: const Key('donation-quantity'), keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.fieldQuantity)),
        const SizedBox(height: 12),
        Text(l.donationMode, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        SegmentedButton<DonationMode>(
          showSelectedIcon: false,
          segments: [for (final m in DonationMode.values) ButtonSegment(value: m, label: Text(donationModeLabel(l, m)))],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: BusyButton(key: const Key('donation-send'), label: l.sendOffer, busy: busy, onPressed: _send)),
      ]),
    );
  }
}
