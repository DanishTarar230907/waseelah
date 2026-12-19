import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waseelah/core/di/composition_root.dart';
import 'package:waseelah/features/requests/domain/entities/delivery_request.dart';
import 'package:waseelah/features/requests/domain/entities/request_enums.dart';
import 'package:waseelah/features/requests/domain/entities/request_filter.dart';
import 'package:waseelah/features/requests/domain/repositories/request_repository.dart';
import 'package:waseelah/features/requests/presentation/pages/requests_feed_page.dart';
import 'package:waseelah/features/auth/presentation/providers/auth_providers.dart';
import 'package:waseelah/features/sectors/domain/entities/sector.dart';
import 'package:waseelah/features/sectors/presentation/providers/sector_providers.dart';
import 'package:waseelah/l10n/app_localizations.dart';

import 'request_usecases_test.dart';

Future<MockRequestRepository> pumpFeed(WidgetTester tester, {required Stream<List<DeliveryRequest>> Function(RequestFilter) feed}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = MockRequestRepository();
  when(() => repo.watchFeed(any())).thenAnswer((i) => feed(i.positionalArguments.first as RequestFilter));
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      requestRepositoryProvider.overrideWithValue(repo as RequestRepository),
      sessionProvider.overrideWith((ref) => Stream.value(null)),
      sectorsProvider.overrideWith((ref) async => const <Sector>[]),
    ],
    child: const MaterialApp(
      localizationsDelegates: [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      home: RequestsFeedPage(),
    ),
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => registerFallbackValue(const RequestFilter()));

  testWidgets('lists requests from the live stream', (tester) async {
    await pumpFeed(tester, feed: (_) => Stream.value([request(RequestStatus.open)]));
    expect(find.text('Meals'), findsOneWidget);
    expect(find.text('Open'), findsWidgets);
  });

  testWidgets('shows an empty message when nothing matches', (tester) async {
    await pumpFeed(tester, feed: (_) => Stream.value(const <DeliveryRequest>[]));
    expect(find.text('No requests match these filters.'), findsOneWidget);
  });

  testWidgets('shows the error with a retry button when the stream fails', (tester) async {
    await pumpFeed(tester, feed: (_) => Stream.error(Exception('boom')));
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('choosing a filter re-queries the feed with it', (tester) async {
    final repo = await pumpFeed(tester, feed: (_) => Stream.value(const <DeliveryRequest>[]));
    await tester.tap(find.textContaining('Type:'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clothes').last);
    await tester.pumpAndSettle();
    verify(() => repo.watchFeed(const RequestFilter(type: RequestType.clothes))).called(greaterThan(0));
  });
}
