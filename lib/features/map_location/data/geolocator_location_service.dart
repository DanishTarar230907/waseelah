import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../../core/errors/failures.dart';
import '../../../core/result/result.dart';
import '../domain/entities/geo_point.dart';
import '../domain/repositories/location_service.dart';

final class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<Result<GeoPoint>> currentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const Err(PermissionFailure('Location is turned off on this device. Turn it on to find people near you.'));
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return const Err(PermissionFailure('Location permission was denied. You can still choose your sector manually.'));
      }
      final position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)).timeout(const Duration(seconds: 12));
      return Success(GeoPoint(position.latitude, position.longitude));
    } on TimeoutException {
      return const Err(ServerFailure('Could not get your location in time. Try again outdoors or choose your sector.'));
    } catch (_) {
      return const Err(ServerFailure('Could not read your location.'));
    }
  }
}
