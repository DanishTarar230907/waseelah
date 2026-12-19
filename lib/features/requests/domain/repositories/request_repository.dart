import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../entities/delivery_request.dart';
import '../entities/nearby_request.dart';
import '../entities/new_request.dart';
import '../entities/request_enums.dart';
import '../entities/request_filter.dart';

abstract interface class RequestRepository {
  Future<Result<List<NearbyRequest>>> nearby(NearbyQuery query);

  /// Live feed: emits the current list and again whenever a request changes (Supabase Realtime).
  Stream<List<DeliveryRequest>> watchFeed(RequestFilter filter);

  /// Live single request (with the accepted provider, if any).
  Stream<DeliveryRequest?> watchRequest(String id);

  /// Live timeline of a request, oldest first.
  Stream<List<DeliveryEvent>> watchEvents(String requestId);

  Future<Result<String>> create(NewRequest request);

  Future<Result<void>> advance(String requestId, RequestStatus to, {String? proofPath, String? note});
}
