import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_profile.dart';
import '../providers/auth_providers.dart';

/// Holds candidates / providers here until an admin approves them (or tells them they were rejected / banned).
class PendingApprovalPage extends ConsumerWidget {
  const PendingApprovalPage({super.key, required this.profile});
  final AppProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    final (icon, title, body) = profile.isBanned
        ? (Icons.block, l.appName, l.bannedBody)
        : profile.verification == VerificationStatus.rejected
            ? (Icons.cancel_outlined, l.pendingTitle, l.rejectedBody)
            : (Icons.hourglass_top_rounded, l.pendingTitle, l.pendingBody);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(body, textAlign: TextAlign.center),
                const SizedBox(height: 28),
                if (!profile.isBanned) BusyButton(label: l.checkAgain, busy: busy, onPressed: () => ref.read(authControllerProvider.notifier).refreshProfile()),
                const SizedBox(height: 10),
                OutlinedButton(onPressed: busy ? null : () => ref.read(authControllerProvider.notifier).signOut(), child: Text(l.signOut)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
