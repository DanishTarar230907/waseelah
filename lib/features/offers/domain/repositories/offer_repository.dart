import '../../../../core/result/result.dart';
import '../entities/new_offer.dart';
import '../entities/offer.dart';

abstract interface class OfferRepository {
  /// Offers on one request that the current user may see (all for the owner, own for a provider, accepted for others).
  Stream<List<Offer>> watchForRequest(String requestId);

  /// The signed-in provider's own offers, newest first.
  Stream<List<Offer>> watchMine();

  Future<Result<void>> make(NewOffer offer);
  Future<Result<void>> accept(String offerId);
  Future<Result<void>> withdraw(String offerId);
}
