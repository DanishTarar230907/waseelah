import '../../../map_location/domain/entities/geo_point.dart';
import '../../domain/entities/nearby_request.dart';
import '../../domain/entities/request_enums.dart';

final class NearbyRequestModel {
  const NearbyRequestModel(this.json);
  factory NearbyRequestModel.fromJson(Map<String, dynamic> json) => NearbyRequestModel(json);
  final Map<String, dynamic> json;

  NearbyRequest toEntity() => NearbyRequest(
        id: json['id'] as String,
        title: json['title'] as String,
        type: RequestType.fromDb(json['type'] as String?),
        status: RequestStatus.fromDb(json['status'] as String?),
        urgency: Urgency.fromDb(json['urgency'] as String?),
        quantity: (json['quantity'] as num).toInt(),
        sectorCode: json['sector_code'] as String,
        distanceMeters: (json['distance_m'] as num).toDouble(),
        point: GeoPoint((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
      );
}
