import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../entities/nearby_candidate.dart';

abstract interface class CandidateRepository {
  Future<Result<List<NearbyCandidate>>> nearby(NearbyQuery query);

  /// Publishes a coarse position and stores the exact one privately (done by the database function).
  Future<Result<void>> setMyLocation(GeoPoint point, String address);
}
