import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../candidates/domain/entities/nearby_candidate.dart';
import '../../../profile/domain/entities/nearby_provider.dart';
import '../../../requests/domain/entities/nearby_request.dart';
import '../../../sectors/domain/entities/sector.dart';
import '../../../sectors/domain/usecases/suggest_sector.dart';
import '../../../sectors/presentation/providers/sector_providers.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/nearby.dart';
import '../../domain/usecases/map_usecases.dart';

enum LocationSource { gps, sector, fallback }

/// Where the map is centred and why.
final class LocationState extends Equatable {
  const LocationState({required this.point, required this.source, this.message, this.locating = false});
  final GeoPoint point;
  final LocationSource source;
  final String? message;
  final bool locating;

  LocationState copyWith({bool? locating}) => LocationState(point: point, source: source, message: message, locating: locating ?? this.locating);

  @override
  List<Object?> get props => [point, source, message, locating];
}

/// Centre of the map. Starts instantly from the user's home sector (or central Islamabad) and then tries the GPS,
/// so the page never waits on a permission prompt.
final userLocationProvider = AsyncNotifierProvider<UserLocationController, LocationState>(UserLocationController.new);

class UserLocationController extends AsyncNotifier<LocationState> {
  @override
  Future<LocationState> build() async {
    final initial = await _fallback();
    Future.microtask(useDeviceLocation);
    return initial;
  }

  Future<LocationState> _fallback([String? message]) async {
    final sectorId = ref.read(sessionProvider).value?.sectorId;
    if (sectorId != null) {
      final sectors = await ref.read(sectorsProvider.future).then<List<Sector>>((v) => v, onError: (_) => <Sector>[]);
      for (final s in sectors) {
        if (s.id == sectorId) return LocationState(point: GeoPoint(s.lat, s.lng), source: LocationSource.sector, message: message);
      }
    }
    return LocationState(point: GeoPoint.islamabad, source: LocationSource.fallback, message: message);
  }

  Future<void> useDeviceLocation() async {
    final current = state.value;
    if (current != null) state = AsyncData(current.copyWith(locating: true));
    final result = await ref.read(getCurrentLocationProvider)(const NoParams());
    switch (result) {
      case Success(:final value):
        state = AsyncData(LocationState(point: value, source: LocationSource.gps));
      case Err(:final failure):
        final fallback = await _fallback(failure.message);
        state = AsyncData(fallback);
    }
  }

  void useSector(Sector sector) => state = AsyncData(LocationState(point: GeoPoint(sector.lat, sector.lng), source: LocationSource.sector));
}

/// Nearest sector to the GPS fix (offline-capable, computed on the cached sector list).
final sectorSuggestionProvider = FutureProvider<SectorSuggestion?>((ref) async {
  final location = ref.watch(userLocationProvider).value;
  if (location == null || location.source != LocationSource.gps) return null;
  final result = await ref.watch(suggestSectorProvider)(location.point);
  return result.valueOrNull;
});

class RadiusController extends Notifier<double> {
  @override
  double build() => 5;
  void set(double km) => state = km;
}

final radiusKmProvider = NotifierProvider<RadiusController, double>(RadiusController.new);

/// Everything found around a point, fetched in parallel.
final class NearbyData extends Equatable {
  const NearbyData({required this.candidates, required this.requests, required this.providers});
  final List<NearbyCandidate> candidates;
  final List<NearbyRequest> requests;
  final List<NearbyProvider> providers;

  bool get isEmpty => candidates.isEmpty && requests.isEmpty && providers.isEmpty;

  @override
  List<Object?> get props => [candidates, requests, providers];
}

final nearbyProvider = FutureProvider.autoDispose.family<NearbyData, NearbyQuery>((ref, query) async {
  final candidatesF = ref.read(getNearbyCandidatesProvider)(query);
  final requestsF = ref.read(getNearbyRequestsProvider)(query);
  final providersF = ref.read(getNearbyProvidersProvider)(query);
  final candidates = await candidatesF;
  final requests = await requestsF;
  final providers = await providersF;
  final failure = candidates.failureOrNull ?? requests.failureOrNull ?? providers.failureOrNull;
  if (failure != null) throw failure;
  return NearbyData(candidates: candidates.valueOrNull!, requests: requests.valueOrNull!, providers: providers.valueOrNull!);
});

/// Saves "my spot" for candidates (home base) and providers (branch).
final locationSaveProvider = AsyncNotifierProvider<LocationSaveController, void>(LocationSaveController.new);

class LocationSaveController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> save(UserRole role, GeoPoint point, String address) async {
    state = const AsyncLoading();
    final params = SaveLocationParams(point: point, address: address);
    final Result<void> result = switch (role) {
      UserRole.candidate => await ref.read(setCandidateLocationProvider)(params),
      UserRole.organization || UserRole.business => await ref.read(setProviderLocationProvider)(params),
      _ => const Err(PermissionFailure('Only candidates and providers have a spot on the map.')),
    };
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    if (result.isSuccess) ref.invalidate(nearbyProvider);
    return result;
  }
}

/// Saves the user's home sector (suggested from GPS) and refreshes the profile.
final homeSectorProvider = AsyncNotifierProvider<HomeSectorController, void>(HomeSectorController.new);

class HomeSectorController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> save(String sectorId) async {
    state = const AsyncLoading();
    final result = await ref.read(updateMySectorProvider)(sectorId);
    if (result.isSuccess) await ref.read(authControllerProvider.notifier).refreshProfile();
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }
}
