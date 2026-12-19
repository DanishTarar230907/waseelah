import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../domain/entities/geo_point.dart';
import '../providers/location_providers.dart';

/// Tap the map to place a pin, add a private address, save. Public viewers only ever see a ~200 m snapped point.
class PickLocationPage extends ConsumerStatefulWidget {
  const PickLocationPage({super.key, required this.role});
  final UserRole role;
  @override
  ConsumerState<PickLocationPage> createState() => _PickLocationPageState();
}

class _PickLocationPageState extends ConsumerState<PickLocationPage> {
  GeoPoint? _pin;
  final _address = TextEditingController();

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l) async {
    final pin = _pin;
    if (pin == null) return;
    final result = await ref.read(locationSaveProvider.notifier).save(widget.role, pin, _address.text.trim());
    if (!mounted) return;
    result.when(
      success: (_) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.locationSaved)));
        Navigator.of(context).pop();
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final center = ref.watch(userLocationProvider).value?.point ?? GeoPoint.islamabad;
    final busy = ref.watch(locationSaveProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(l.setMySpot)),
      body: Column(children: [
        Expanded(child: ref.watch(mapServiceProvider).buildMap(center: center, markers: const [], pin: _pin, onTap: (p) => setState(() => _pin = p))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_pin == null ? l.tapMapToPlace : '${_pin!.lat.toStringAsFixed(5)}, ${_pin!.lng.toStringAsFixed(5)}', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 10),
              TextField(controller: _address, decoration: InputDecoration(labelText: l.addressLabel, prefixIcon: const Icon(Icons.lock_outline))),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: BusyButton(label: l.saveLocation, busy: busy, onPressed: _pin == null ? null : () => _save(l))),
            ]),
          ),
        ),
      ]),
    );
  }
}
