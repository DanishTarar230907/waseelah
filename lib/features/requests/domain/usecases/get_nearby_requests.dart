import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../../map_location/domain/usecases/map_usecases.dart';
import '../entities/nearby_request.dart';
import '../repositories/request_repository.dart';

final class GetNearbyRequests implements UseCase<List<NearbyRequest>, NearbyQuery> {
  const GetNearbyRequests(this._repository);
  final RequestRepository _repository;

  @override
  Future<Result<List<NearbyRequest>>> call(NearbyQuery q) async {
    final invalid = validateNearby(q);
    return invalid != null ? Err(invalid) : _repository.nearby(q);
  }
}
