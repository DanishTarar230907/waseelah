import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../../map_location/domain/usecases/map_usecases.dart';
import '../entities/nearby_provider.dart';
import '../repositories/profile_repositories.dart';

final class GetNearbyProviders implements UseCase<List<NearbyProvider>, NearbyQuery> {
  const GetNearbyProviders(this._repository);
  final ProviderRepository _repository;

  @override
  Future<Result<List<NearbyProvider>>> call(NearbyQuery q) async {
    final invalid = validateNearby(q);
    return invalid != null ? Err(invalid) : _repository.nearby(q);
  }
}

final class SetProviderLocation implements UseCase<void, SaveLocationParams> {
  const SetProviderLocation(this._repository);
  final ProviderRepository _repository;

  @override
  Future<Result<void>> call(SaveLocationParams p) async {
    final invalid = validateSaveLocation(p);
    return invalid != null ? Err(invalid) : _repository.setMyLocation(p.point, p.address.trim());
  }
}

final class UpdateMySector implements UseCase<void, String> {
  const UpdateMySector(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<void>> call(String sectorId) async {
    if (sectorId.isEmpty) return const Err(ValidationFailure('Choose a sector.'));
    return _repository.updateMySector(sectorId);
  }
}
