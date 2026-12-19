import '../../../../core/result/result.dart';
import '../entities/geo_point.dart';

/// Device positioning behind an interface (geolocator today; a fake in tests).
abstract interface class LocationService {
  /// Asks for permission if needed and returns the current position, or a Failure explaining why not.
  Future<Result<GeoPoint>> currentLocation();
}
