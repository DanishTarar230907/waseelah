import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../entities/nearby_provider.dart';

abstract interface class ProviderRepository {
  Future<Result<List<NearbyProvider>>> nearby(NearbyQuery query);
  Future<Result<void>> setMyLocation(GeoPoint point, String address);
}

abstract interface class ProfileRepository {
  /// Stores the signed-in user's home sector.
  Future<Result<void>> updateMySector(String sectorId);
}
