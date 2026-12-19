import '../../../../core/result/result.dart';
import '../entities/new_listing.dart';
import '../entities/surplus_listing.dart';

abstract interface class SurplusRepository {
  /// Everything currently on offer, soonest expiry first (live).
  Stream<List<SurplusListing>> watchAvailable();

  /// The signed-in provider's own listings (active and past), newest first (live).
  Stream<List<SurplusListing>> watchMine();

  Future<Result<void>> create(NewListing listing);

  /// Takes a listing off the shelf.
  Future<Result<void>> deactivate(String listingId);
}
