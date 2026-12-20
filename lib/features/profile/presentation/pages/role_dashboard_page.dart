import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/locale_controller.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/app_profile.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/widgets/labels.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';

/// Landing screen for every role. Role-specific sections are added by later features as extra [sections]; this
/// shell only knows about the profile, so new roles/features extend it instead of modifying it.
class RoleDashboardPage extends ConsumerWidget {
  const RoleDashboardPage({super.key, required this.profile, this.sections = const [], this.onRefresh});
  final AppProfile profile;
  final List<Widget> sections;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    ref.watch(pushRegistrationProvider); // registers this device for push while signed in (no-op until FCM is bound)
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          const NotificationBell(),
          TextButton(onPressed: () => ref.read(localeProvider.notifier).toggle(), child: Text(l.language)),
          IconButton(tooltip: l.signOut, icon: const Icon(Icons.logout), onPressed: () => ref.read(authControllerProvider.notifier).signOut()),
        ],
      ),
      body: _Refreshable(onRefresh: onRefresh, child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(20), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              CircleAvatar(radius: 28, child: Icon(roleIcon(profile.role), size: 28)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.welcome(profile.fullName), style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(roleLabel(l, profile.role)),
              ])),
              if (profile.isApproved) VerifiedBadge(label: l.verified),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        ...sections,
        if (sections.isEmpty) EmptyView(message: l.emptyList),
        const SizedBox(height: 16),
        Row(children: [
          const Icon(Icons.shield_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(l.dignityReminder, style: Theme.of(context).textTheme.bodySmall)),
        ]),
      ])),
    );
  }
}

class _Refreshable extends StatelessWidget {
  const _Refreshable({required this.onRefresh, required this.child});
  final Future<void> Function()? onRefresh;
  final Widget child;
  @override
  Widget build(BuildContext context) => onRefresh == null ? child : RefreshIndicator(onRefresh: onRefresh!, child: child);
}
