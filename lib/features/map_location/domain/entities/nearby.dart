import 'package:equatable/equatable.dart';

import 'geo_point.dart';

/// Search area for the "nearby" lookups.
final class NearbyQuery extends Equatable {
  const NearbyQuery({required this.center, this.radiusKm = 5});
  final GeoPoint center;
  final double radiusKm;

  @override
  List<Object?> get props => [center, radiusKm];
}

/// What kind of thing a map marker / list row stands for. New kinds are added here, not in the map code.
enum MarkerKind { candidate, request, provider }

/// A pin on the map, independent of the map library.
final class MapMarker extends Equatable {
  const MapMarker({required this.id, required this.kind, required this.point, required this.title, required this.subtitle, required this.distanceMeters, this.verified = false, this.details = const {}});

  final String id;
  final MarkerKind kind;
  final GeoPoint point;
  final String title;
  final String subtitle;
  final double distanceMeters;
  final bool verified;

  /// Extra label/value pairs shown in the details sheet.
  final Map<String, String> details;

  @override
  List<Object?> get props => [id, kind, point, title, subtitle, distanceMeters, verified, details];
}
