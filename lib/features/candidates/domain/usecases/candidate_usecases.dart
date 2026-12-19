import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../../map_location/domain/usecases/map_usecases.dart';
import '../entities/nearby_candidate.dart';
import '../repositories/candidate_repository.dart';

final class GetNearbyCandidates implements UseCase<List<NearbyCandidate>, NearbyQuery> {
  const GetNearbyCandidates(this._repository);
  final CandidateRepository _repository;

  @override
  Future<Result<List<NearbyCandidate>>> call(NearbyQuery q) async {
    final invalid = validateNearby(q);
    return invalid != null ? Err(invalid) : _repository.nearby(q);
  }
}

final class SetCandidateLocation implements UseCase<void, SaveLocationParams> {
  const SetCandidateLocation(this._repository);
  final CandidateRepository _repository;

  @override
  Future<Result<void>> call(SaveLocationParams p) async {
    final invalid = validateSaveLocation(p);
    return invalid != null ? Err(invalid) : _repository.setMyLocation(p.point, p.address.trim());
  }
}
