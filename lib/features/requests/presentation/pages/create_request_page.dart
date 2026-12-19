import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/presentation/providers/location_providers.dart';
import '../../domain/entities/new_request.dart';
import '../../domain/entities/request_enums.dart';
import '../providers/request_providers.dart';
import '../widgets/request_labels.dart';

/// Candidates describe what they need and tap the map where it should be delivered (the exact point stays private).
class CreateRequestPage extends ConsumerStatefulWidget {
  const CreateRequestPage({super.key});
  @override
  ConsumerState<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends ConsumerState<CreateRequestPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _note = TextEditingController();
  final _address = TextEditingController();
  RequestType _type = RequestType.food;
  Urgency _urgency = Urgency.normal;
  GeoPoint? _pin;
  Uint8List? _photo;

  @override
  void dispose() {
    for (final c in [_title, _quantity, _note, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto(bool camera) async {
    final bytes = await ref.read(photoPickerProvider).pick(camera: camera);
    if (bytes != null && mounted) setState(() => _photo = bytes);
  }

  Future<void> _submit(GeoPoint point) async {
    if (!_form.currentState!.validate()) return;
    final request = NewRequest(
      type: _type,
      title: _title.text,
      quantity: int.tryParse(_quantity.text.trim()) ?? 0,
      urgency: _urgency,
      point: point,
      note: _note.text,
      addressHint: _address.text,
    );
    final result = await ref.read(createRequestControllerProvider.notifier).submit(request, photo: _photo);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    result.when(
      success: (id) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.requestCreated)));
        context.pushReplacement('/requests/$id');
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final center = ref.watch(userLocationProvider).value?.point ?? GeoPoint.islamabad;
    final point = _pin ?? center;
    final busy = ref.watch(createRequestControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l.newRequest)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          SegmentedButton<RequestType>(
            showSelectedIcon: false,
            segments: [for (final t in RequestType.values) ButtonSegment(value: t, icon: Icon(typeIcon(t)), label: Text(typeLabel(l, t)))],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _title,
            decoration: InputDecoration(labelText: l.fieldTitle),
            maxLength: NewRequest.maxTitle,
            validator: (v) => (v ?? '').trim().length < 3 ? l.invalidField : null,
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.fieldQuantity),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return n == null || n < 1 || n > NewRequest.maxQuantity ? l.invalidField : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<Urgency>(
                initialValue: _urgency,
                decoration: InputDecoration(labelText: l.filterUrgency),
                items: [for (final u in Urgency.values) DropdownMenuItem(value: u, child: Text(urgencyLabel(l, u)))],
                onChanged: (v) => setState(() => _urgency = v ?? _urgency),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextFormField(controller: _note, decoration: InputDecoration(labelText: l.fieldNote), maxLines: 3, maxLength: NewRequest.maxNote),
          const SizedBox(height: 12),
          Text(l.pickDeliveryPoint, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ref.watch(mapServiceProvider).buildMap(center: center, markers: const [], pin: point, onTap: (p) => setState(() => _pin = p)),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(controller: _address, decoration: InputDecoration(labelText: l.fieldAddressHint, prefixIcon: const Icon(Icons.lock_outline))),
          const SizedBox(height: 16),
          if (_photo != null) ...[
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_photo!, height: 160, width: double.infinity, fit: BoxFit.cover)),
            TextButton.icon(onPressed: () => setState(() => _photo = null), icon: const Icon(Icons.delete_outline), label: Text(l.removePhoto)),
          ] else
            Row(children: [
              OutlinedButton.icon(onPressed: () => _pickPhoto(true), icon: const Icon(Icons.photo_camera_outlined), label: Text(l.addPhoto)),
              const SizedBox(width: 12),
              IconButton.outlined(onPressed: () => _pickPhoto(false), icon: const Icon(Icons.photo_library_outlined)),
            ]),
          const SizedBox(height: 4),
          Text(l.photoNoFaces, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: BusyButton(label: l.submitRequest, busy: busy, onPressed: () => _submit(point))),
        ]),
      ),
    );
  }
}
