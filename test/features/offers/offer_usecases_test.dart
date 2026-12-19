import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/offers/domain/entities/new_offer.dart';
import 'package:waseelah/features/offers/domain/repositories/offer_repository.dart';
import 'package:waseelah/features/offers/domain/usecases/offer_usecases.dart';

class MockOfferRepository extends Mock implements OfferRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const NewOffer(requestId: 'r')));
  late MockOfferRepository repo;
  setUp(() => repo = MockOfferRepository());

  group('NewOffer.validate', () {
    final now = DateTime(2026, 1, 1, 12);
    test('minimal offer is valid', () => expect(const NewOffer(requestId: 'r').validate(), isNull));
    test('past delivery time is rejected', () => expect(NewOffer(requestId: 'r', eta: now.subtract(const Duration(minutes: 1))).validate(now: now), isA<ValidationFailure>()));
    test('future delivery time is accepted', () => expect(NewOffer(requestId: 'r', eta: now.add(const Duration(hours: 2))).validate(now: now), isNull));
    test('very long message is rejected', () => expect(NewOffer(requestId: 'r', message: 'x' * 501).validate(), isA<ValidationFailure>()));
  });

  group('MakeOffer', () {
    test('invalid offers never reach the repository', () async {
      final r = await MakeOffer(repo)(NewOffer(requestId: 'r', eta: DateTime(2000)));
      expect(r.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repo.make(any()));
    });

    test('valid offers are forwarded', () async {
      when(() => repo.make(any())).thenAnswer((_) async => const Success(null));
      final r = await MakeOffer(repo)(const NewOffer(requestId: 'r', message: 'We can deliver'));
      expect(r.isSuccess, isTrue);
      verify(() => repo.make(any())).called(1);
    });

    test('server rejections (e.g. not verified) are returned as-is', () async {
      when(() => repo.make(any())).thenAnswer((_) async => const Err(PermissionFailure('Your account is waiting for admin approval.')));
      final r = await MakeOffer(repo)(const NewOffer(requestId: 'r'));
      expect(r.failureOrNull, isA<PermissionFailure>());
    });
  });

  test('AcceptOffer and WithdrawOffer delegate to the repository', () async {
    when(() => repo.accept('o1')).thenAnswer((_) async => const Success(null));
    when(() => repo.withdraw('o2')).thenAnswer((_) async => const Success(null));
    expect((await AcceptOffer(repo)('o1')).isSuccess, isTrue);
    expect((await WithdrawOffer(repo)('o2')).isSuccess, isTrue);
  });
}
