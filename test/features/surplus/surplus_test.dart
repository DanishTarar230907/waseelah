import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/utils/format.dart';
import 'package:waseelah/core/widgets/expiry_countdown.dart';
import 'package:waseelah/features/profile/domain/entities/provider_type.dart';
import 'package:waseelah/features/surplus_listings/domain/entities/new_listing.dart';
import 'package:waseelah/features/surplus_listings/domain/entities/surplus_listing.dart';
import 'package:waseelah/features/surplus_listings/domain/repositories/surplus_repository.dart';
import 'package:waseelah/features/surplus_listings/domain/usecases/surplus_usecases.dart';
import 'package:waseelah/l10n/app_localizations.dart';

class MockSurplusRepository extends Mock implements SurplusRepository {}

void main() {
  final now = DateTime(2026, 1, 1, 12);
  setUpAll(() => registerFallbackValue(NewListing(productName: 'x', quantity: 1, expiresAt: DateTime(2030), foodSafeConfirmed: true)));
  NewListing listing({String name = 'Bread', int qty = 10, Duration life = const Duration(hours: 3), bool safe = true}) =>
      NewListing(productName: name, quantity: qty, expiresAt: now.add(life), foodSafeConfirmed: safe);

  group('NewListing.validate', () {
    test('accepts a normal listing', () => expect(listing().validate(now: now), isNull));
    test('food safety confirmation is mandatory', () => expect(listing(safe: false).validate(now: now), isA<ValidationFailure>()));
    test('expiry must be in the future', () => expect(listing(life: const Duration(minutes: -5)).validate(now: now), isA<ValidationFailure>()));
    test('expiry is capped at 7 days', () {
      expect(listing(life: const Duration(days: 7)).validate(now: now), isNull);
      expect(listing(life: const Duration(days: 8)).validate(now: now), isA<ValidationFailure>());
    });
    test('name and quantity limits', () {
      expect(listing(name: ' ').validate(now: now), isA<ValidationFailure>());
      expect(listing(qty: 0).validate(now: now), isA<ValidationFailure>());
      expect(listing(qty: 10001).validate(now: now), isA<ValidationFailure>());
    });
  });

  test('CreateListing does not call the repository for invalid input', () async {
    final repo = MockSurplusRepository();
    final r = await CreateListing(repo)(NewListing(productName: 'Bread', quantity: 1, expiresAt: DateTime.now().add(const Duration(hours: 2)), foodSafeConfirmed: false));
    expect(r.failureOrNull, isA<ValidationFailure>());
    verifyNever(() => repo.create(any()));
  });

  test('SurplusListing availability', () {
    SurplusListing make({bool active = true, Duration life = const Duration(hours: 1)}) => SurplusListing(
        id: 'l', providerId: 'p', providerName: 'Bakery', providerType: ProviderType.bakery, productName: 'Bread', quantity: 1, unit: 'x', expiresAt: now.add(life), isActive: active, createdAt: now);
    expect(make().isAvailable(now), isTrue);
    expect(make(active: false).isAvailable(now), isFalse);
    expect(make(life: const Duration(minutes: -1)).isAvailable(now), isFalse);
  });

  group('formatRemaining', () {
    test('formats days, hours, minutes', () {
      expect(formatRemaining(const Duration(days: 2, hours: 3)), '2 d 3 h');
      expect(formatRemaining(const Duration(hours: 2, minutes: 5)), '2 h 05 m');
      expect(formatRemaining(const Duration(minutes: 35)), '35 m');
      expect(formatRemaining(const Duration(seconds: 20)), '<1 m');
    });
    test('null once time is up', () {
      expect(formatRemaining(Duration.zero), isNull);
      expect(formatRemaining(const Duration(minutes: -3)), isNull);
    });
  });

  group('ExpiryCountdown', () {
    Future<void> pump(WidgetTester t, Duration left) => t.pumpWidget(MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ExpiryCountdown(expiresAt: now.add(left), now: () => now)),
        ));

    testWidgets('shows the time left', (t) async {
      await pump(t, const Duration(hours: 2, minutes: 5));
      expect(find.text('Expires in 2 h 05 m'), findsOneWidget);
    });

    testWidgets('shows Expired when past', (t) async {
      await pump(t, const Duration(minutes: -1));
      expect(find.text('Expired'), findsOneWidget);
    });
  });
}
