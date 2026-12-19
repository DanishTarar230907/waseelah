import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/delivery_request.dart';
import '../entities/new_request.dart';
import '../entities/request_enums.dart';
import '../entities/request_filter.dart';
import '../entities/request_state_machine.dart';
import '../repositories/request_repository.dart';

final class WatchRequestFeed implements StreamUseCase<List<DeliveryRequest>, RequestFilter> {
  const WatchRequestFeed(this._repository);
  final RequestRepository _repository;
  @override
  Stream<List<DeliveryRequest>> call(RequestFilter filter) => _repository.watchFeed(filter);
}

final class WatchRequest implements StreamUseCase<DeliveryRequest?, String> {
  const WatchRequest(this._repository);
  final RequestRepository _repository;
  @override
  Stream<DeliveryRequest?> call(String id) => _repository.watchRequest(id);
}

final class WatchRequestEvents implements StreamUseCase<List<DeliveryEvent>, String> {
  const WatchRequestEvents(this._repository);
  final RequestRepository _repository;
  @override
  Stream<List<DeliveryEvent>> call(String requestId) => _repository.watchEvents(requestId);
}

final class CreateRequest implements UseCase<String, NewRequest> {
  const CreateRequest(this._repository);
  final RequestRepository _repository;

  @override
  Future<Result<String>> call(NewRequest request) async {
    final invalid = request.validate();
    return invalid != null ? Err(invalid) : _repository.create(request);
  }
}

final class AdvanceParams {
  const AdvanceParams({required this.request, required this.to, this.proofPath, this.note});
  final DeliveryRequest request;
  final RequestStatus to;
  final String? proofPath;
  final String? note;
}

/// Moves a request along its lifecycle. Illegal moves and a missing proof photo are rejected before any network call.
final class AdvanceRequest implements UseCase<void, AdvanceParams> {
  const AdvanceRequest(this._repository);
  final RequestRepository _repository;

  @override
  Future<Result<void>> call(AdvanceParams p) {
    if (!RequestStateMachine.canTransition(p.request.status, p.to)) {
      return Future.value(Err(InvalidTransitionFailure('A request that is ${p.request.status.dbValue} cannot become ${p.to.dbValue}.')));
    }
    if (p.to == RequestStatus.distributed && (p.proofPath == null || p.proofPath!.trim().isEmpty)) {
      return Future.value(const Err(ValidationFailure('A proof photo is needed to mark this as distributed.')));
    }
    return _repository.advance(p.request.id, p.to, proofPath: p.proofPath, note: p.note);
  }
}
