import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../pages/pick_location_page.dart';

/// Shown to candidates and providers so people nearby can find them.
class SetLocationCard extends StatelessWidget {
  const SetLocationCard({super.key, required this.role});
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.setMySpot, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(l.setMySpotHint),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.place_outlined),
            label: Text(l.setMySpot),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PickLocationPage(role: role))),
          ),
        ]),
      ),
    );
  }
}
