import 'package:flutter_test/flutter_test.dart';
import 'package:waseelah/features/auth/domain/entities/user_role.dart';
import 'package:waseelah/features/requests/domain/entities/request_enums.dart';
import 'package:waseelah/features/requests/domain/entities/request_state_machine.dart';

void main() {
  group('transitions mirror the database', () {
    test('happy path is allowed step by step', () {
      const path = [RequestStatus.open, RequestStatus.offered, RequestStatus.accepted, RequestStatus.outForDelivery, RequestStatus.received, RequestStatus.distributed, RequestStatus.closed];
      for (var i = 0; i < path.length - 1; i++) {
        expect(RequestStateMachine.canTransition(path[i], path[i + 1]), isTrue, reason: '${path[i]} -> ${path[i + 1]}');
      }
    });

    test('skipping steps or going backwards is rejected', () {
      expect(RequestStateMachine.canTransition(RequestStatus.open, RequestStatus.received), isFalse);
      expect(RequestStateMachine.canTransition(RequestStatus.accepted, RequestStatus.open), isFalse);
      expect(RequestStateMachine.canTransition(RequestStatus.received, RequestStatus.cancelled), isFalse);
    });

    test('terminal states have no exits', () {
      for (final s in [RequestStatus.closed, RequestStatus.cancelled, RequestStatus.expired]) {
        expect(RequestStateMachine.isTerminal(s), isTrue);
        expect(RequestStateMachine.actionsFor(s, RequestActor.admin), isEmpty);
      }
    });

    test('an offered request can fall back to open', () => expect(RequestStateMachine.canTransition(RequestStatus.offered, RequestStatus.open), isTrue));
  });

  group('who may do what', () {
    List<RequestStatus> tos(RequestStatus s, RequestActor a) => RequestStateMachine.actionsFor(s, a).map((x) => x.to).toList();

    test('only the accepted provider dispatches', () {
      expect(tos(RequestStatus.accepted, RequestActor.acceptedProvider), [RequestStatus.outForDelivery]);
      expect(tos(RequestStatus.accepted, RequestActor.other), isEmpty);
      expect(tos(RequestStatus.accepted, RequestActor.owner), [RequestStatus.cancelled]);
    });

    test('the owner confirms receipt, distributes with proof, then closes', () {
      expect(tos(RequestStatus.outForDelivery, RequestActor.owner), [RequestStatus.received]);
      final distribute = RequestStateMachine.actionsFor(RequestStatus.received, RequestActor.owner).single;
      expect(distribute.to, RequestStatus.distributed);
      expect(distribute.requiresProof, isTrue);
      expect(tos(RequestStatus.distributed, RequestActor.owner), [RequestStatus.closed]);
    });

    test('strangers and donors get no actions', () {
      for (final s in RequestStatus.values) {
        expect(RequestStateMachine.actionsFor(s, RequestActor.other), isEmpty, reason: s.name);
      }
    });

    test('only admins can expire; cancelling is destructive', () {
      expect(tos(RequestStatus.open, RequestActor.admin), containsAll([RequestStatus.cancelled, RequestStatus.expired]));
      expect(tos(RequestStatus.open, RequestActor.owner), [RequestStatus.cancelled]);
      expect(RequestStateMachine.actionsFor(RequestStatus.open, RequestActor.owner).single.destructive, isTrue);
    });

    test('every offered action is a legal transition', () {
      for (final s in RequestStatus.values) {
        for (final a in RequestActor.values) {
          for (final action in RequestStateMachine.actionsFor(s, a)) {
            expect(RequestStateMachine.canTransition(s, action.to), isTrue);
          }
        }
      }
    });
  });

  group('actorFor', () {
    test('admin wins, then owner, then accepted provider', () {
      expect(RequestStateMachine.actorFor(userId: 'a', role: UserRole.admin, candidateId: 'c'), RequestActor.admin);
      expect(RequestStateMachine.actorFor(userId: 'c', role: UserRole.candidate, candidateId: 'c'), RequestActor.owner);
      expect(RequestStateMachine.actorFor(userId: 'p', role: UserRole.organization, candidateId: 'c', acceptedProviderId: 'p'), RequestActor.acceptedProvider);
      expect(RequestStateMachine.actorFor(userId: 'd', role: UserRole.donor, candidateId: 'c', acceptedProviderId: 'p'), RequestActor.other);
    });
  });
}
