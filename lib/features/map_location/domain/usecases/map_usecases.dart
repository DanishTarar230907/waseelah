import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/geo_point.dart';
import '../entities/nearby.dart';
import '../repositories/location_service.dart';

final class GetCurrentLocation implements UseCase<GeoPoint, NoParams> {
  const GetCurrentLocation(this._service);
  final LocationService _service;

  @override
  Future<Result<GeoPoint>> call(NoParams params) => _service.currentLocation();
}

/// Shared input rules for every "nearby" search: a real coordinate and a sensible radius.
Failure? validateNearby(NearbyQuery q) {
  if (!q.center.isValid) return const ValidationFailure('That location is not valid.');
  if (q.radiusKm <= 0 || q.radiusKm > 50) return const ValidationFailure('Choose a search radius between 0 and 50 km.');
  return null;
}

/// Where the user is picking a spot for themselves (candidate home base / provider branch).
final class SaveLocationParams {
  const SaveLocationParams({required this.point, this.address = ''});
  final GeoPoint point;
  final String address;
}

Failure? validateSaveLocation(SaveLocationParams p) => p.point.isValid ? null : const ValidationFailure('Pick a valid spot on the map.');
