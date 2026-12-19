import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/new_listing.dart';
import '../entities/surplus_listing.dart';
import '../repositories/surplus_repository.dart';

final class WatchAvailableSurplus implements StreamUseCase<List<SurplusListing>, NoParams> {
  const WatchAvailableSurplus(this._repository);
  final SurplusRepository _repository;
  @override
  Stream<List<SurplusListing>> call(NoParams params) => _repository.watchAvailable();
}

final class WatchMyListings implements StreamUseCase<List<SurplusListing>, NoParams> {
  const WatchMyListings(this._repository);
  final SurplusRepository _repository;
  @override
  Stream<List<SurplusListing>> call(NoParams params) => _repository.watchMine();
}

final class CreateListing implements UseCase<void, NewListing> {
  const CreateListing(this._repository);
  final SurplusRepository _repository;

  @override
  Future<Result<void>> call(NewListing listing) async {
    final invalid = listing.validate();
    return invalid != null ? Err(invalid) : _repository.create(listing);
  }
}

final class DeactivateListing implements UseCase<void, String> {
  const DeactivateListing(this._repository);
  final SurplusRepository _repository;
  @override
  Future<Result<void>> call(String listingId) => _repository.deactivate(listingId);
}
