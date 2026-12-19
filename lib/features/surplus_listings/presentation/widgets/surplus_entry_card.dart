import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';

/// Dashboard shortcut to the surplus food feed.
class SurplusEntryCard extends StatelessWidget {
  const SurplusEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.bakery_dining_outlined),
        title: Text(l.surplusTitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/surplus'),
      ),
    );
  }
}
