import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waseelah/core/di/composition_root.dart';
import 'package:waseelah/core/push/push_service.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/auth/presentation/providers/auth_providers.dart';
import 'package:waseelah/features/notifications/domain/entities/app_notification.dart';
import 'package:waseelah/features/notifications/domain/repositories/notification_repository.dart';
import 'package:waseelah/features/notifications/presentation/pages/notifications_page.dart';
import 'package:waseelah/features/notifications/presentation/providers/notification_providers.dart';
import 'package:waseelah/l10n/app_localizations.dart';

import '../../support/fakes.dart';

class MockNotificationRepository extends Mock implements NotificationRepository {}

class MockDeviceTokenRepository extends Mock implements DeviceTokenRepository {}

class FakePush implements PushService {
  FakePush(this.token);
  final String? token;
  @override
  Future<String?> requestToken() async => token;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<String> get onTapRoute => const Stream.empty();
  @override
  Future<String?> initialRoute() async => null;
  @override
  String get platform => 'android';
}

AppNotification note(String id, {Map<String, dynamic> data = const {}, DateTime? readAt}) => AppNotification(id: id, title: 'Title $id', body: 'Body $id', data: data, createdAt: DateTime.now(), readAt: readAt);

void main() {
  group('AppNotification.route', () {
    test('request notifications open the request', () => expect(note('1', data: {'request_id': 'r9'}).route, '/requests/r9'));
    test('donation notifications open donations', () => expect(note('1', data: {'donation_offer_id': 'd1'}).route, '/donations'));
    test('others have no target', () => expect(note('1').route, isNull));
    test('unread when readAt is null', () {
      expect(note('1').isUnread, isTrue);
      expect(note('1', readAt: DateTime(2026)).isUnread, isFalse);
    });
  });

  group('page + providers', () {
    Future<(MockNotificationRepository, ProviderContainer)> pump(WidgetTester tester, List<AppNotification> items) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = MockNotificationRepository();
      when(() => repo.watchMine()).thenAnswer((_) => Stream.value(items));
      when(() => repo.markRead(any())).thenAnswer((_) async => const Success(null));
      when(() => repo.markAllRead()).thenAnswer((_) async => const Success(null));
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs), notificationRepositoryProvider.overrideWithValue(repo), sessionProvider.overrideWith((ref) => Stream.value(profile()))],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: NotificationsPage(),
        ),
      ));
      await tester.pumpAndSettle();
      return (repo, container);
    }

    testWidgets('lists notifications, counts unread, marks one read on tap', (tester) async {
      final (repo, container) = await pump(tester, [note('a'), note('b', readAt: DateTime(2026))]);
      expect(find.text('Title a'), findsOneWidget);
      expect(find.text('Title b'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(container.read(unreadCountProvider), 1);
      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      verify(() => repo.markRead('a')).called(1);
    });

    testWidgets('mark all read calls the repository', (tester) async {
      final (repo, _) = await pump(tester, [note('a'), note('b')]);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      verify(() => repo.markAllRead()).called(1);
    });

    testWidgets('empty state', (tester) async {
      await pump(tester, const []);
      expect(find.text('You have no notifications yet.'), findsOneWidget);
    });
  });

  group('push registration', () {
    test('registers the token while signed in', () async {
      final tokens = MockDeviceTokenRepository();
      when(() => tokens.register(any(), any())).thenAnswer((_) async => const Success(null));
      when(() => tokens.unregister(any())).thenAnswer((_) async => const Success(null));
      final container = ProviderContainer(retry: (_, _) => null, overrides: [
        sessionProvider.overrideWith((ref) => Stream.value(profile())),
        pushServiceProvider.overrideWithValue(FakePush('tok-1')),
        deviceTokenRepositoryProvider.overrideWithValue(tokens),
      ]);
      addTearDown(container.dispose);
      container.listen(sessionProvider, (_, _) {});
      await container.read(sessionProvider.future);
      container.listen(pushRegistrationProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      verify(() => tokens.register('tok-1', 'android')).called(1);
    });

    test('does nothing with the default no-op push service', () async {
      final tokens = MockDeviceTokenRepository();
      final container = ProviderContainer(retry: (_, _) => null, overrides: [
        sessionProvider.overrideWith((ref) => Stream.value(profile())),
        deviceTokenRepositoryProvider.overrideWithValue(tokens),
      ]);
      addTearDown(container.dispose);
      container.listen(sessionProvider, (_, _) {});
      await container.read(sessionProvider.future);
      container.listen(pushRegistrationProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      verifyNever(() => tokens.register(any(), any()));
    });
  });
}
