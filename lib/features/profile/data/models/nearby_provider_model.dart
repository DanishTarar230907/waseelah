import '../../../map_location/domain/entities/geo_point.dart';
import '../../domain/entities/nearby_provider.dart';
import '../../domain/entities/provider_type.dart';

final class NearbyProviderModel {
  const NearbyProviderModel(this.json);
  factory NearbyProviderModel.fromJson(Map<String, dynamic> json) => NearbyProviderModel(json);
  final Map<String, dynamic> json;

  NearbyProvider toEntity() => NearbyProvider(
        userId: json['user_id'] as String,
        orgName: json['org_name'] as String,
        type: ProviderType.fromDb(json['provider_type'] as String?),
        distanceMeters: (json['distance_m'] as num).toDouble(),
        point: GeoPoint((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
      );
}
