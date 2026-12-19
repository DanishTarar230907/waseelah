import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../domain/entities/nearby_request.dart';
import '../../domain/repositories/request_repository.dart';
import '../datasources/request_remote_data_source.dart';

final class RequestRepositoryImpl implements RequestRepository {
  const RequestRepositoryImpl(this._remote);
  final RequestRemoteDataSource _remote;

  @override
  Future<Result<List<NearbyRequest>>> nearby(NearbyQuery query) =>
      guardCall(() async => (await _remote.nearby(query)).map((m) => m.toEntity()).toList());
}
