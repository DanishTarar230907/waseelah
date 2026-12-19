import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/map_location/domain/entities/geo_point.dart';
import 'package:waseelah/features/requests/domain/entities/delivery_request.dart';
import 'package:waseelah/features/requests/domain/entities/new_request.dart';
import 'package:waseelah/features/requests/domain/entities/request_enums.dart';
import 'package:waseelah/features/requests/domain/repositories/request_repository.dart';
import 'package:waseelah/features/requests/domain/usecases/request_usecases.dart';

class MockRequestRepository extends Mock implements RequestRepository {}

NewRequest newRequest({String title = 'Two ration bags', int quantity = 2, GeoPoint point = GeoPoint.islamabad, String note = ''}) =>
    NewRequest(type: RequestType.ration, title: title, quantity: quantity, urgency: Urgency.normal, point: point, note: note);

DeliveryRequest request(RequestStatus status) => DeliveryRequest(
      id: 'r1',
      candidateId: 'c1',
      candidateName: 'Candidate',
      candidateVerified: true,
      sectorId: 's1',
      sectorCode: 'F-7',
      type: RequestType.food,
      title: 'Meals',
      quantity: 3,
      note: '',
      urgency: Urgency.normal,
      status: status,
      expiresAt: DateTime(2030),
      createdAt: DateTime(2026),
      point: GeoPoint.islamabad,
    );

void main() {
  setUpAll(() {
    registerFallbackValue(newRequest());
    registerFallbackValue(RequestStatus.open);
  });

  late MockRequestRepository repo;
  setUp(() => repo = MockRequestRepository());

  group('NewRequest.validate', () {
    test('accepts a normal request', () => expect(newRequest().validate(), isNull));
    test('rejects short title', () => expect(newRequest(title: 'ab').validate(), isA<ValidationFailure>()));
    test('rejects zero or huge quantity', () {
      expect(newRequest(quantity: 0).validate(), isA<ValidationFailure>());
      expect(newRequest(quantity: 1001).validate(), isA<ValidationFailure>());
    });
    test('rejects invalid coordinates', () => expect(newRequest(point: const GeoPoint(95, 0)).validate(), isA<ValidationFailure>()));
    test('rejects very long note', () => expect(newRequest(note: 'x' * 501).validate(), isA<ValidationFailure>()));
  });

  group('CreateRequest', () {
    test('invalid input never reaches the repository', () async {
      final r = await CreateRequest(repo)(newRequest(title: ''));
      expect(r.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repo.create(any()));
    });

    test('valid input is forwarded and the new id returned', () async {
      when(() => repo.create(any())).thenAnswer((_) async => const Success('abc'));
      final r = await CreateRequest(repo)(newRequest());
      expect(r.valueOrNull, 'abc');
    });

    test('server errors pass through', () async {
      when(() => repo.create(any())).thenAnswer((_) async => const Err(PermissionFailure('Your account is waiting for admin approval.')));
      final r = await CreateRequest(repo)(newRequest());
      expect(r.failureOrNull, isA<PermissionFailure>());
    });
  });

  group('AdvanceRequest', () {
    test('illegal transition is rejected locally', () async {
      final r = await AdvanceRequest(repo)(AdvanceParams(request: request(RequestStatus.open), to: RequestStatus.received));
      expect(r.failureOrNull, isA<InvalidTransitionFailure>());
      verifyNever(() => repo.advance(any(), any(), proofPath: any(named: 'proofPath'), note: any(named: 'note')));
    });

    test('distributing without proof is rejected locally', () async {
      final r = await AdvanceRequest(repo)(AdvanceParams(request: request(RequestStatus.received), to: RequestStatus.distributed));
      expect(r.failureOrNull, isA<ValidationFailure>());
    });

    test('distributing with proof calls the repository', () async {
      when(() => repo.advance('r1', RequestStatus.distributed, proofPath: 'u/p.jpg', note: null)).thenAnswer((_) async => const Success(null));
      final r = await AdvanceRequest(repo)(AdvanceParams(request: request(RequestStatus.received), to: RequestStatus.distributed, proofPath: 'u/p.jpg'));
      expect(r.isSuccess, isTrue);
      verify(() => repo.advance('r1', RequestStatus.distributed, proofPath: 'u/p.jpg', note: null)).called(1);
    });
  });
}
