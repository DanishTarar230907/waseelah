import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/new_listing.dart';
import '../providers/surplus_providers.dart';

/// Providers publish surplus food at their saved branch spot. A food-safety confirmation is mandatory.
class CreateListingPage extends ConsumerStatefulWidget {
  const CreateListingPage({super.key});
  @override
  ConsumerState<CreateListingPage> createState() => _CreateListingPageState();
}

class _CreateListingPageState extends ConsumerState<CreateListingPage> {
  final _form = GlobalKey<FormState>();
  final _product = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _unit = TextEditingController(text: 'items');
  final _address = TextEditingController();
  Duration _lifetime = const Duration(hours: 6);
  bool _foodSafe = false;
  Uint8List? _photo;

  static const _lifetimes = [Duration(hours: 2), Duration(hours: 4), Duration(hours: 6), Duration(hours: 12), Duration(hours: 24), Duration(hours: 48)];

  @override
  void dispose() {
    for (final c in [_product, _quantity, _unit, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(bool camera) async {
    final bytes = await ref.read(photoPickerProvider).pick(camera: camera);
    if (bytes != null && mounted) setState(() => _photo = bytes);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final listing = NewListing(
      productName: _product.text,
      quantity: int.tryParse(_quantity.text.trim()) ?? 0,
      unit: _unit.text,
      expiresAt: DateTime.now().add(_lifetime),
      foodSafeConfirmed: _foodSafe,
      branchAddress: _address.text,
    );
    final result = await ref.read(listingActionsProvider.notifier).publish(listing, photo: _photo);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    result.when(
      success: (_) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.listingPublished)));
        context.pop();
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(listingActionsProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(l.publishSurplus)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          TextFormField(controller: _product, decoration: InputDecoration(labelText: l.listingProduct), validator: (v) => (v ?? '').trim().length < 2 ? l.invalidField : null),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.fieldQuantity),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return n == null || n < 1 || n > NewListing.maxQuantity ? l.invalidField : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: TextFormField(controller: _unit, decoration: InputDecoration(labelText: l.listingUnit))),
          ]),
          const SizedBox(height: 16),
          Text(l.listingExpiry, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 8, children: [for (final d in _lifetimes) ChoiceChip(label: Text(l.hoursShort(d.inHours)), selected: _lifetime == d, onSelected: (_) => setState(() => _lifetime = d))]),
          const SizedBox(height: 12),
          TextFormField(controller: _address, decoration: InputDecoration(labelText: l.listingBranchAddress)),
          const SizedBox(height: 16),
          if (_photo != null) ...[
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_photo!, height: 160, width: double.infinity, fit: BoxFit.cover)),
            TextButton.icon(onPressed: () => setState(() => _photo = null), icon: const Icon(Icons.delete_outline), label: Text(l.removePhoto)),
          ] else
            Row(children: [
              OutlinedButton.icon(onPressed: () => _pick(true), icon: const Icon(Icons.photo_camera_outlined), label: Text(l.addPhoto)),
              const SizedBox(width: 12),
              IconButton.outlined(onPressed: () => _pick(false), icon: const Icon(Icons.photo_library_outlined)),
            ]),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _foodSafe,
            onChanged: (v) => setState(() => _foodSafe = v ?? false),
            title: Text(l.foodSafeConfirm),
          ),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: BusyButton(label: l.publishSurplus, busy: busy, onPressed: _foodSafe ? _submit : null)),
          const SizedBox(height: 8),
          Text(l.setBranchFirst, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
    );
  }
}
