import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/app_notification.dart';

final notificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) {
  // Re-subscribe when the signed-in user changes.
  ref.watch(sessionProvider.select((s) => s.value?.id));
  return ref.watch(watchNotificationsProvider)(const NoParams());
});

/// Number shown on the bell.
final unreadCountProvider = Provider.autoDispose<int>((ref) => (ref.watch(notificationsProvider).value ?? const <AppNotification>[]).where((n) => n.isUnread).length);

class NotificationActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> markRead(String id) => ref.read(markNotificationReadProvider)(id);
  Future<Result<void>> markAllRead() => ref.read(markAllNotificationsReadProvider)(const NoParams());
}

final notificationActionsProvider = AsyncNotifierProvider<NotificationActions, void>(NotificationActions.new);

/// Registers this device for push while signed in and removes the token on sign-out.
/// With the default `NoopPushService` it does nothing; bind a Firebase `PushService` to enable it.
final pushRegistrationProvider = Provider<void>((ref) {
  final uid = ref.watch(sessionProvider.select((s) => s.value?.id));
  if (uid == null) return;
  final push = ref.read(pushServiceProvider);
  final register = ref.read(registerDeviceTokenProvider);
  final unregister = ref.read(unregisterDeviceTokenProvider);
  String? current;

  Future<void> registerToken(String token) async {
    current = token;
    await register((token: token, platform: push.platform));
  }

  push.requestToken().then((t) {
    if (t != null) registerToken(t);
  });
  final sub = push.onTokenRefresh.listen(registerToken);
  ref.onDispose(() {
    sub.cancel();
    final t = current;
    if (t != null) unregister(t); // best effort: the next user's registration also takes the token over
  });
});

/// Opens the screen a tapped push notification points to (while running or when it launched the app).
final pushNavigationProvider = Provider<void>((ref) {
  final push = ref.read(pushServiceProvider);
  final router = ref.read(routerProvider);
  push.initialRoute().then((r) {
    if (r != null) router.push(r);
  });
  final sub = push.onTapRoute.listen(router.push);
  ref.onDispose(sub.cancel);
});
