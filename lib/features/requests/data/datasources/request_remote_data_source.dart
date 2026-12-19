import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../map_location/domain/entities/nearby.dart';
import '../models/nearby_request_model.dart';

abstract interface class RequestRemoteDataSource {
  Future<List<NearbyRequestModel>> nearby(NearbyQuery query);
}

final class SupabaseRequestRemoteDataSource implements RequestRemoteDataSource {
  SupabaseRequestRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Future<List<NearbyRequestModel>> nearby(NearbyQuery q) async {
    final rows = await _client.rpc('nearby_requests', params: {'p_lat': q.center.lat, 'p_lng': q.center.lng, 'p_radius_km': q.radiusKm}) as List;
    return rows.cast<Map<String, dynamic>>().map(NearbyRequestModel.fromJson).toList();
  }
}
