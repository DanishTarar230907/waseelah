import 'package:equatable/equatable.dart';

import '../../../map_location/domain/entities/geo_point.dart';
import 'provider_type.dart';

/// A verified organization / business found by the `nearby_providers` RPC.
final class NearbyProvider extends Equatable {
  const NearbyProvider({required this.userId, required this.orgName, required this.type, required this.distanceMeters, required this.point});

  final String userId;
  final String orgName;
  final ProviderType type;
  final double distanceMeters;
  final GeoPoint point;

  @override
  List<Object?> get props => [userId, orgName, type, distanceMeters, point];
}
