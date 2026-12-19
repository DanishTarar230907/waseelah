import 'package:equatable/equatable.dart';

import '../../../map_location/domain/entities/geo_point.dart';
import 'request_enums.dart';

/// Row of the public request feed as returned by the `nearby_requests` RPC (coarse location only).
final class NearbyRequest extends Equatable {
  const NearbyRequest({required this.id, required this.title, required this.type, required this.status, required this.urgency, required this.quantity, required this.sectorCode, required this.distanceMeters, required this.point});

  final String id;
  final String title;
  final RequestType type;
  final RequestStatus status;
  final Urgency urgency;
  final int quantity;
  final String sectorCode;
  final double distanceMeters;
  final GeoPoint point;

  @override
  List<Object?> get props => [id, title, type, status, urgency, quantity, sectorCode, distanceMeters, point];
}
