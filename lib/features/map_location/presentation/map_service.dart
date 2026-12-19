import 'package:flutter/widgets.dart';

import '../domain/entities/geo_point.dart';
import '../domain/entities/nearby.dart';

/// The only thing pages know about maps. Implement this to switch map libraries (flutter_map -> Google Maps ...).
abstract interface class MapService {
  Widget buildMap({
    required GeoPoint center,
    required List<MapMarker> markers,
    double zoom = 14,
    ValueChanged<MapMarker>? onMarkerTap,
    ValueChanged<GeoPoint>? onTap,

    /// A pin the user is currently placing (location picker).
    GeoPoint? pin,
  });
}
