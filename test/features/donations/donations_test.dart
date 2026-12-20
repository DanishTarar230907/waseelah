import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waseelah/core/di/composition_root.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/donations/domain/entities/donation_offer.dart';
import 'package:waseelah/features/donations/domain/entities/donation_state_machine.dart';
import 'package:waseelah/features/donations/domain/entities/new_donation_offer.dart';
import 'package:waseelah/features/donations/domain/repositories/donation_repository.dart';
import 'package:waseelah/features/donations/domain/usecases/donation_usecases.dart';
import 'package:waseelah/features/donations/presentation/widgets/donation_sheet.dart';
import 'package:waseelah/l10n/app_localizations.dart';

class MockDonationRepository extends Mock implements DonationRepository {}

DonationOffer offer(DonationStatus s) => DonationOffer(
    id: 'd1', donorId: 'donor', donorName: 'Donor', candidateId: 'cand', candidateName: 'Cand', sectorCode: 'F-7', description: 'Rice', quantity: 2, mode: DonationMode.pickup, status: s, createdAt: DateTime(2026));

void main() {
  setUpAll(() {
    registerFallbackValue(const NewDonationOffer(candidateId: 'c', description: 'x', quantity: 1, mode: DonationMode.pickup));
    registerFallbackValue(DonationStatus.pending);
  });

  group('NewDonationOffer.validate', () {
    NewDonationOffer make({String id = 'c', String d = 'Two bags of rice', int q = 2}) => NewDonationOffer(candidateId: id, description: d, quantity: q, mode: DonationMode.dropoff);
    test('valid', () => expect(make().validate(), isNull));
    test('needs a candidate', () => expect(make(id: '').validate(), isA<ValidationFailure>()));
    test('needs a description', () => expect(make(d: 'a').validate(), isA<ValidationFailure>()));
    test('quantity bounds', () {
      expect(make(q: 0).validate(), isA<ValidationFailure>());
      expect(make(q: 1001).validate(), isA<ValidationFailure>());
    });
  });

  group('DonationStateMachine', () {
    test('legal transitions', () {
      expect(DonationStateMachine.canTransition(DonationStatus.pending, DonationStatus.accepted), isTrue);
      expect(DonationStateMachine.canTransition(DonationStatus.accepted, DonationStatus.completed), isTrue);
      expect(DonationStateMachine.canTransition(DonationStatus.pending, DonationStatus.completed), isFalse);
      expect(DonationStateMachine.canTransition(DonationStatus.completed, DonationStatus.cancelled), isFalse);
      expect(DonationStateMachine.canTransition(DonationStatus.declined, DonationStatus.accepted), isFalse);
    });

    test('candidates answer, donors only cancel', () {
      expect(DonationStateMachine.actionsFor(DonationStatus.pending, DonationViewer.candidate), unorderedEquals([DonationStatus.accepted, DonationStatus.declined]));
      expect(DonationStateMachine.actionsFor(DonationStatus.pending, DonationViewer.donor), [DonationStatus.cancelled]);
      expect(DonationStateMachine.actionsFor(DonationStatus.accepted, DonationViewer.candidate), [DonationStatus.completed]);
      expect(DonationStateMachine.actionsFor(DonationStatus.accepted, DonationViewer.donor), [DonationStatus.cancelled]);
      expect(DonationStateMachine.actionsFor(DonationStatus.pending, DonationViewer.other), isEmpty);
      expect(DonationStateMachine.actionsFor(DonationStatus.completed, DonationViewer.candidate), isEmpty);
    });

    test('viewerFor', () {
      expect(DonationStateMachine.viewerFor(userId: 'cand', donorId: 'donor', candidateId: 'cand'), DonationViewer.candidate);
      expect(DonationStateMachine.viewerFor(userId: 'donor', donorId: 'donor', candidateId: 'cand'), DonationViewer.donor);
      expect(DonationStateMachine.viewerFor(userId: 'x', donorId: 'donor', candidateId: 'cand'), DonationViewer.other);
    });
  });

  group('use cases', () {
    late MockDonationRepository repo;
    setUp(() => repo = MockDonationRepository());

    test('CreateDonationOffer rejects invalid input locally', () async {
      final r = await CreateDonationOffer(repo)(const NewDonationOffer(candidateId: 'c', description: '', quantity: 1, mode: DonationMode.pickup));
      expect(r.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repo.create(any()));
    });

    test('RespondDonationOffer blocks illegal moves and forwards legal ones', () async {
      when(() => repo.respond('d1', DonationStatus.accepted)).thenAnswer((_) async => const Success(null));
      final bad = await RespondDonationOffer(repo)(RespondParams(offer: offer(DonationStatus.completed), to: DonationStatus.accepted));
      expect(bad.failureOrNull, isA<InvalidTransitionFailure>());
      final ok = await RespondDonationOffer(repo)(RespondParams(offer: offer(DonationStatus.pending), to: DonationStatus.accepted));
      expect(ok.isSuccess, isTrue);
      verify(() => repo.respond('d1', DonationStatus.accepted)).called(1);
    });
  });

  testWidgets('donation sheet sends a trimmed offer for the chosen candidate', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = MockDonationRepository();
    when(() => repo.create(any())).thenAnswer((_) async => const Success(null));
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs), donationRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) => Scaffold(body: TextButton(onPressed: () => showDonationSheet(context, candidateId: 'cand-1', candidateName: 'Ali'), child: const Text('open')))),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('donation-description')), '  Two bags of rice ');
    await tester.enterText(find.byKey(const Key('donation-quantity')), '3');
    await tester.tap(find.byKey(const Key('donation-send')));
    await tester.pumpAndSettle();
    final sent = verify(() => repo.create(captureAny())).captured.single as NewDonationOffer;
    expect(sent.candidateId, 'cand-1');
    expect(sent.description.trim(), 'Two bags of rice');
    expect(sent.quantity, 3);
    expect(find.text('Donation offer sent'), findsOneWidget);
  });
}
