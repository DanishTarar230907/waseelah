import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../domain/entities/nearby_provider.dart';
import '../../domain/repositories/profile_repositories.dart';
import '../datasources/profile_remote_data_sources.dart';

final class ProviderRepositoryImpl implements ProviderRepository {
  const ProviderRepositoryImpl(this._remote);
  final ProviderRemoteDataSource _remote;

  @override
  Future<Result<List<NearbyProvider>>> nearby(NearbyQuery query) =>
      guardCall(() async => (await _remote.nearby(query)).map((m) => m.toEntity()).toList());

  @override
  Future<Result<void>> setMyLocation(GeoPoint point, String address) => guardCall(() => _remote.setMyLocation(point, address));
}

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<void>> updateMySector(String sectorId) => guardCall(() => _remote.updateMySector(sectorId));
}
