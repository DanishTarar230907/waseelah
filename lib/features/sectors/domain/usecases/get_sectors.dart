import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/sector.dart';
import '../repositories/sector_repository.dart';

final class GetSectors implements UseCase<List<Sector>, NoParams> {
  const GetSectors(this._repository);
  final SectorRepository _repository;

  @override
  Future<Result<List<Sector>>> call(NoParams params) => _repository.getSectors();
}
