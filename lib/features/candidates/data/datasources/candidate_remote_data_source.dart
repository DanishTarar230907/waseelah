import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../models/nearby_candidate_model.dart';

abstract interface class CandidateRemoteDataSource {
  Future<List<NearbyCandidateModel>> nearby(NearbyQuery query);
  Future<void> setMyLocation(GeoPoint point, String address);
}

final class SupabaseCandidateRemoteDataSource implements CandidateRemoteDataSource {
  SupabaseCandidateRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Future<List<NearbyCandidateModel>> nearby(NearbyQuery q) async {
    final rows = await _client.rpc('nearby_candidates', params: {'p_lat': q.center.lat, 'p_lng': q.center.lng, 'p_radius_km': q.radiusKm}) as List;
    return rows.cast<Map<String, dynamic>>().map(NearbyCandidateModel.fromJson).toList();
  }

  @override
  Future<void> setMyLocation(GeoPoint point, String address) =>
      _client.rpc('set_candidate_location', params: {'p_lat': point.lat, 'p_lng': point.lng, 'p_address': address});
}
