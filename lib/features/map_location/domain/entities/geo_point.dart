import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A WGS84 coordinate (pure Dart so the domain never depends on a map library).
final class GeoPoint extends Equatable {
  const GeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  /// Islamabad city centre, used when neither GPS nor a home sector is available.
  static const islamabad = GeoPoint(33.6844, 73.0479);

  bool get isValid => lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;

  /// Great-circle (haversine) distance in metres.
  double distanceTo(GeoPoint other) {
    const earthRadius = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(other.lat - lat);
    final dLng = rad(other.lng - lng);
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat)) * math.cos(rad(other.lat)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadius * math.asin(math.min(1, math.sqrt(a)));
  }

  @override
  List<Object?> get props => [lat, lng];
}
