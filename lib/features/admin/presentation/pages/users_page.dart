import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/app_profile.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/widgets/labels.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_labels.dart';

/// Admin user list. With [pendingOnly] it is the approval queue (Approve / Reject); otherwise search + ban.
class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key, this.pendingOnly = false});
  final bool pendingOnly;
  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  String _search = '';

  Future<void> _run(Future<Result<void>> Function() action) async {
    final l = AppLocalizations.of(context);
    final result = await action();
    if (!mounted) return;
    result.when(
      success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.userUpdated))),
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final users = ref.watch(widget.pendingOnly ? pendingUsersProvider : allUsersProvider);
    final busy = ref.watch(adminActionsProvider).isLoading;
    final actions = ref.read(adminActionsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(widget.pendingOnly ? l.verificationQueue : l.allUsers)),
      body: Column(children: [
        if (!widget.pendingOnly)
          Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: TextField(decoration: InputDecoration(hintText: l.searchUsers, prefixIcon: const Icon(Icons.search)), onChanged: (v) => setState(() => _search = v.trim().toLowerCase()))),
        Expanded(
          child: users.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(widget.pendingOnly ? pendingUsersProvider : allUsersProvider)),
            data: (all) {
              final list = [for (final u in all) if (_search.isEmpty || u.displayName.toLowerCase().contains(_search) || u.fullName.toLowerCase().contains(_search)) u];
              if (list.isEmpty) return EmptyView(message: widget.pendingOnly ? l.noPending : l.noUsers);
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (_, i) => _UserCard(
                  user: list[i],
                  busy: busy,
                  pendingOnly: widget.pendingOnly,
                  onVerify: (u, s) => _run(() => actions.setVerification(u, s)),
                  onBan: (u, b) => _run(() => actions.setBanned(u, b)),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.busy, required this.pendingOnly, required this.onVerify, required this.onBan});
  final AdminUser user;
  final bool busy;
  final bool pendingOnly;
  final void Function(AdminUser, VerificationStatus) onVerify;
  final void Function(AdminUser, bool) onBan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isAdmin = user.role == UserRole.admin;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(child: Icon(roleIcon(user.role))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.displayName, style: theme.textTheme.titleMedium),
              Text('${roleLabel(l, user.role)}${user.sectorCode != null ? ' · ${user.sectorCode}' : ''} · ${formatDateTime(user.createdAt)}', style: theme.textTheme.bodySmall),
            ])),
            if (user.isBanned) Chip(label: Text(l.bannedLabel), backgroundColor: theme.colorScheme.errorContainer) else Chip(label: Text(verificationLabel(l, user.verification))),
          ]),
          if (!isAdmin) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (user.verification != VerificationStatus.approved && user.role != UserRole.donor)
                FilledButton(key: Key('approve-${user.id}'), onPressed: busy ? null : () => onVerify(user, VerificationStatus.approved), child: Text(l.approve)),
              if (user.verification == VerificationStatus.pending && user.role != UserRole.donor)
                OutlinedButton(key: Key('reject-${user.id}'), onPressed: busy ? null : () => onVerify(user, VerificationStatus.rejected), child: Text(l.reject)),
              if (!pendingOnly) OutlinedButton(key: Key('ban-${user.id}'), onPressed: busy ? null : () => onBan(user, !user.isBanned), child: Text(user.isBanned ? l.unbanUser : l.banUser)),
            ]),
          ],
        ]),
      ),
    );
  }
}
