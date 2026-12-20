import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_role.dart';

class DonationsEntryCard extends StatelessWidget {
  const DonationsEntryCard({super.key, required this.role});
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.card_giftcard),
        title: Text(role == UserRole.candidate ? l.donationInbox : l.myDonations),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/donations'),
      ),
    );
  }
}
