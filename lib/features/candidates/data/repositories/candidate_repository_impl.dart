import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../domain/entities/nearby_candidate.dart';
import '../../domain/repositories/candidate_repository.dart';
import '../datasources/candidate_remote_data_source.dart';

final class CandidateRepositoryImpl implements CandidateRepository {
  const CandidateRepositoryImpl(this._remote);
  final CandidateRemoteDataSource _remote;

  @override
  Future<Result<List<NearbyCandidate>>> nearby(NearbyQuery query) =>
      guardCall(() async => (await _remote.nearby(query)).map((m) => m.toEntity()).toList());

  @override
  Future<Result<void>> setMyLocation(GeoPoint point, String address) => guardCall(() => _remote.setMyLocation(point, address));
}
