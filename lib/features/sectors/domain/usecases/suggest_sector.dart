import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import '../entities/sector.dart';
import '../repositories/sector_repository.dart';

final class SectorSuggestion extends Equatable {
  const SectorSuggestion(this.sector, this.distanceMeters);
  final Sector sector;
  final double distanceMeters;

  @override
  List<Object?> get props => [sector, distanceMeters];
}

/// Picks the sector whose centre is nearest to the user. Works offline on the cached sector list.
final class SuggestSector implements UseCase<SectorSuggestion, GeoPoint> {
  const SuggestSector(this._repository, {this.maxDistanceMeters = 6000});
  final SectorRepository _repository;

  /// Sectors are ~2 km wide; further than this the user is outside the covered grid.
  final double maxDistanceMeters;

  @override
  Future<Result<SectorSuggestion>> call(GeoPoint point) async {
    if (!point.isValid) return const Err(ValidationFailure('That location is not valid.'));
    final sectors = await _repository.getSectors();
    return sectors.when(
      success: (list) {
        if (list.isEmpty) return const Err(NotFoundFailure('No sectors are available yet.'));
        SectorSuggestion? best;
        for (final s in list) {
          final d = point.distanceTo(GeoPoint(s.lat, s.lng));
          if (best == null || d < best.distanceMeters) best = SectorSuggestion(s, d);
        }
        return best!.distanceMeters > maxDistanceMeters
            ? const Err(NotFoundFailure('You seem to be outside the sectors Waseelah covers. Pick your sector manually.'))
            : Success(best);
      },
      failure: Err.new,
    );
  }
}
