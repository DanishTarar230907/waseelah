import 'package:equatable/equatable.dart';

import '../../../map_location/domain/entities/geo_point.dart';

/// A verified volunteer found by the `nearby_candidates` RPC (coarse location only).
final class NearbyCandidate extends Equatable {
  const NearbyCandidate({required this.userId, required this.fullName, required this.sectorCode, required this.distanceMeters, required this.point});

  final String userId;
  final String fullName;
  final String sectorCode;
  final double distanceMeters;
  final GeoPoint point;

  @override
  List<Object?> get props => [userId, fullName, sectorCode, distanceMeters, point];
}
