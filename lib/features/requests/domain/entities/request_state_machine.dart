import '../../../auth/domain/entities/user_role.dart';
import 'request_enums.dart';

/// Who is looking at a request. Decides which transitions they may trigger.
enum RequestActor { owner, acceptedProvider, admin, other }

/// A button the detail page can offer.
final class RequestAction {
  const RequestAction(this.to, {this.requiresProof = false, this.destructive = false});
  final RequestStatus to;
  final bool requiresProof;
  final bool destructive;
}

/// Pure-Dart mirror of the Postgres state machine (`request_transition_allowed` / `advance_request`).
/// The database stays the source of truth; this exists so the UI only offers moves the server will accept.
abstract final class RequestStateMachine {
  static const Map<RequestStatus, Set<RequestStatus>> _allowed = {
    RequestStatus.open: {RequestStatus.offered, RequestStatus.cancelled, RequestStatus.expired},
    RequestStatus.offered: {RequestStatus.open, RequestStatus.accepted, RequestStatus.cancelled, RequestStatus.expired},
    RequestStatus.accepted: {RequestStatus.outForDelivery, RequestStatus.cancelled},
    RequestStatus.outForDelivery: {RequestStatus.received},
    RequestStatus.received: {RequestStatus.distributed},
    RequestStatus.distributed: {RequestStatus.closed},
  };

  static bool canTransition(RequestStatus from, RequestStatus to) => _allowed[from]?.contains(to) ?? false;

  static bool isTerminal(RequestStatus s) => (_allowed[s] ?? const {}).isEmpty;

  /// Moves [actor] may start from [status] through `advance_request` (offers are handled by make/accept offer).
  static List<RequestAction> actionsFor(RequestStatus status, RequestActor actor) {
    final result = <RequestAction>[];
    for (final to in _allowed[status] ?? const <RequestStatus>{}) {
      final allowed = switch (to) {
        RequestStatus.outForDelivery => actor == RequestActor.acceptedProvider,
        RequestStatus.received || RequestStatus.closed => actor == RequestActor.owner || actor == RequestActor.admin,
        RequestStatus.cancelled => actor == RequestActor.owner || actor == RequestActor.admin,
        RequestStatus.distributed => actor == RequestActor.owner,
        RequestStatus.expired => actor == RequestActor.admin,
        _ => false, // offered / accepted / open come from the offers flow
      };
      if (allowed) result.add(RequestAction(to, requiresProof: to == RequestStatus.distributed, destructive: to == RequestStatus.cancelled || to == RequestStatus.expired));
    }
    return result;
  }

  static RequestActor actorFor({required String userId, required UserRole role, required String candidateId, String? acceptedProviderId}) {
    if (role == UserRole.admin) return RequestActor.admin;
    if (userId == candidateId) return RequestActor.owner;
    if (acceptedProviderId != null && userId == acceptedProviderId) return RequestActor.acceptedProvider;
    return RequestActor.other;
  }
}
