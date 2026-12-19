import '../../../map_location/domain/entities/geo_point.dart';
import '../../domain/entities/nearby_candidate.dart';

final class NearbyCandidateModel {
  const NearbyCandidateModel(this.json);
  factory NearbyCandidateModel.fromJson(Map<String, dynamic> json) => NearbyCandidateModel(json);
  final Map<String, dynamic> json;

  NearbyCandidate toEntity() => NearbyCandidate(
        userId: json['user_id'] as String,
        fullName: (json['full_name'] as String?)?.trim().isNotEmpty == true ? json['full_name'] as String : 'Volunteer',
        sectorCode: json['sector_code'] as String,
        distanceMeters: (json['distance_m'] as num).toDouble(),
        point: GeoPoint((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
      );
}
