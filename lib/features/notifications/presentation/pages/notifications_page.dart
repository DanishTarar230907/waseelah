import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notification_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  String _day(AppLocalizations l, DateTime t, DateTime now) {
    final d = DateTime(t.year, t.month, t.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return l.today;
    if (diff == 1) return l.yesterday;
    return formatDateTime(t).split(',').first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadCountProvider);
    final actions = ref.read(notificationActionsProvider.notifier);

    Future<void> open(AppNotification n) async {
      if (n.isUnread) await actions.markRead(n.id);
      final route = n.route;
      if (route != null && context.mounted) context.push(route);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle), actions: [if (unread > 0) TextButton(onPressed: actions.markAllRead, child: Text(l.markAllRead))]),
      body: items.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(notificationsProvider)),
        data: (list) {
          if (list.isEmpty) return EmptyView(message: l.noNotifications, icon: Icons.notifications_none);
          final now = DateTime.now();
          final children = <Widget>[];
          String? lastDay;
          for (final n in list) {
            final day = _day(l, n.createdAt.toLocal(), now);
            if (day != lastDay) {
              children.add(Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text(day, style: Theme.of(context).textTheme.labelLarge)));
              lastDay = day;
            }
            children.add(ListTile(
              key: ValueKey(n.id),
              leading: Icon(n.isUnread ? Icons.circle : Icons.circle_outlined, size: 12, color: n.isUnread ? Theme.of(context).colorScheme.primary : null),
              title: Text(n.title, style: TextStyle(fontWeight: n.isUnread ? FontWeight.w700 : FontWeight.w400)),
              subtitle: n.body.isEmpty ? null : Text(n.body, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: n.route != null ? const Icon(Icons.chevron_right) : null,
              onTap: () => open(n),
            ));
          }
          return RefreshIndicator(onRefresh: () async => ref.invalidate(notificationsProvider), child: ListView(children: children));
        },
      ),
    );
  }
}
