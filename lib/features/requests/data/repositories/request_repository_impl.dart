import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../../domain/entities/delivery_request.dart';
import '../../domain/entities/nearby_request.dart';
import '../../domain/entities/new_request.dart';
import '../../domain/entities/request_enums.dart';
import '../../domain/entities/request_filter.dart';
import '../../domain/repositories/request_repository.dart';
import '../datasources/request_remote_data_source.dart';

final class RequestRepositoryImpl implements RequestRepository {
  const RequestRepositoryImpl(this._remote);
  final RequestRemoteDataSource _remote;

  @override
  Future<Result<List<NearbyRequest>>> nearby(NearbyQuery query) => guardCall(() async => (await _remote.nearby(query)).map((m) => m.toEntity()).toList());

  // Stream errors are mapped to Failures so the UI shows friendly messages.
  @override
  Stream<List<DeliveryRequest>> watchFeed(RequestFilter filter) => _mapErrors(_remote.watchFeed(filter));

  @override
  Stream<DeliveryRequest?> watchRequest(String id) => _mapErrors(_remote.watchRequest(id));

  @override
  Stream<List<DeliveryEvent>> watchEvents(String requestId) => _mapErrors(_remote.watchEvents(requestId));

  @override
  Future<Result<String>> create(NewRequest request) => guardCall(() => _remote.create(request));

  @override
  Future<Result<void>> advance(String requestId, RequestStatus to, {String? proofPath, String? note}) =>
      guardCall(() => _remote.advance(requestId, to, proofPath: proofPath, note: note));

  Stream<T> _mapErrors<T>(Stream<T> source) => source.handleError((Object e, StackTrace st) => throw mapException(e));
}
