import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../map_location/domain/entities/geo_point.dart';
import '../../../map_location/domain/entities/nearby.dart';
import '../models/nearby_provider_model.dart';

abstract interface class ProviderRemoteDataSource {
  Future<List<NearbyProviderModel>> nearby(NearbyQuery query);
  Future<void> setMyLocation(GeoPoint point, String address);
}

abstract interface class ProfileRemoteDataSource {
  Future<void> updateMySector(String sectorId);
}

final class SupabaseProviderRemoteDataSource implements ProviderRemoteDataSource {
  SupabaseProviderRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Future<List<NearbyProviderModel>> nearby(NearbyQuery q) async {
    final rows = await _client.rpc('nearby_providers', params: {'p_lat': q.center.lat, 'p_lng': q.center.lng, 'p_radius_km': q.radiusKm}) as List;
    return rows.cast<Map<String, dynamic>>().map(NearbyProviderModel.fromJson).toList();
  }

  @override
  Future<void> setMyLocation(GeoPoint point, String address) =>
      _client.rpc('set_provider_location', params: {'p_lat': point.lat, 'p_lng': point.lng, 'p_address': address});
}

final class SupabaseProfileRemoteDataSource implements ProfileRemoteDataSource {
  SupabaseProfileRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Future<void> updateMySector(String sectorId) async {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const AuthException('Please sign in again.');
    await _client.from('profiles').update({'sector_id': sectorId}).eq('id', id);
  }
}
