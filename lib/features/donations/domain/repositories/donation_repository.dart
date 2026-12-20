import '../../../../core/result/result.dart';
import '../entities/donation_offer.dart';
import '../entities/new_donation_offer.dart';

abstract interface class DonationRepository {
  /// Offers the signed-in user made (donor) or received (candidate), newest first, live.
  Stream<List<DonationOffer>> watchMine();

  Future<Result<void>> create(NewDonationOffer offer);
  Future<Result<void>> respond(String offerId, DonationStatus to);
}
