import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_role.dart';

/// Dashboard shortcuts into the request feed (candidates also get "My requests" and "New request").
class RequestsEntryCard extends StatelessWidget {
  const RequestsEntryCard({super.key, required this.role});
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.requestsTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(spacing: 12, runSpacing: 8, children: [
            if (role == UserRole.candidate) FilledButton.icon(onPressed: () => context.push('/requests/new'), icon: const Icon(Icons.add), label: Text(l.newRequest)),
            if (role == UserRole.candidate) OutlinedButton.icon(onPressed: () => context.push('/requests/mine'), icon: const Icon(Icons.person_outline), label: Text(l.myRequests)),
            OutlinedButton.icon(onPressed: () => context.push('/requests'), icon: const Icon(Icons.list_alt), label: Text(l.openRequests)),
          ]),
        ]),
      ),
    );
  }
}
