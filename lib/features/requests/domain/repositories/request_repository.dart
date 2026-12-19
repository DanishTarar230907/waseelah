import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../entities/nearby_request.dart';

abstract interface class RequestRepository {
  Future<Result<List<NearbyRequest>>> nearby(NearbyQuery query);
}
