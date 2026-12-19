import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/entities/geo_point.dart';
import '../domain/entities/nearby.dart';
import 'map_service.dart';

Color markerColor(MarkerKind kind) => switch (kind) {
      MarkerKind.candidate => AppColors.candidate,
      MarkerKind.request => AppColors.request,
      MarkerKind.provider => AppColors.provider,
    };

IconData markerIcon(MarkerKind kind) => switch (kind) {
      MarkerKind.candidate => Icons.diversity_3,
      MarkerKind.request => Icons.volunteer_activism,
      MarkerKind.provider => Icons.storefront,
    };

/// OpenStreetMap tiles through flutter_map (no API key needed).
final class FlutterMapService implements MapService {
  const FlutterMapService();

  @override
  Widget buildMap({required GeoPoint center, required List<MapMarker> markers, double zoom = 14, ValueChanged<MapMarker>? onMarkerTap, ValueChanged<GeoPoint>? onTap, GeoPoint? pin}) =>
      _OsmMap(center: center, zoom: zoom, markers: markers, onMarkerTap: onMarkerTap, onTap: onTap, pin: pin);
}

class _OsmMap extends StatefulWidget {
  const _OsmMap({required this.center, required this.zoom, required this.markers, this.onMarkerTap, this.onTap, this.pin});
  final GeoPoint center;
  final double zoom;
  final List<MapMarker> markers;
  final ValueChanged<MapMarker>? onMarkerTap;
  final ValueChanged<GeoPoint>? onTap;
  final GeoPoint? pin;

  @override
  State<_OsmMap> createState() => _OsmMapState();
}

class _OsmMapState extends State<_OsmMap> {
  final _controller = MapController();

  @override
  void didUpdateWidget(covariant _OsmMap old) {
    super.didUpdateWidget(old);
    if (old.center != widget.center) _controller.move(LatLng(widget.center.lat, widget.center.lng), widget.zoom);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = LatLng(widget.center.lat, widget.center.lng);
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCenter: me,
        initialZoom: widget.zoom,
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
        onTap: widget.onTap == null ? null : (_, p) => widget.onTap!(GeoPoint(p.latitude, p.longitude)),
      ),
      children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'pk.waseelah.waseelah'),
        MarkerLayer(markers: [
          Marker(point: me, width: 22, height: 22, child: const _YouDot()),
          for (final m in widget.markers)
            Marker(
              point: LatLng(m.point.lat, m.point.lng),
              width: 46,
              height: 46,
              child: GestureDetector(
                onTap: widget.onMarkerTap == null ? null : () => widget.onMarkerTap!(m),
                child: Tooltip(message: m.title, child: _Pin(color: markerColor(m.kind), icon: markerIcon(m.kind))),
              ),
            ),
          if (widget.pin != null)
            Marker(point: LatLng(widget.pin!.lat, widget.pin!.lng), width: 48, height: 48, alignment: Alignment.topCenter, child: const Icon(Icons.location_on, size: 48, color: Colors.redAccent)),
        ]),
        const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.color, required this.icon});
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)]),
        child: Icon(icon, color: Colors.white, size: 22),
      );
}

class _YouDot extends StatelessWidget {
  const _YouDot();
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black38)]),
      );
}
