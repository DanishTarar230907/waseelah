import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/new_offer.dart';
import '../entities/offer.dart';
import '../repositories/offer_repository.dart';

final class WatchRequestOffers implements StreamUseCase<List<Offer>, String> {
  const WatchRequestOffers(this._repository);
  final OfferRepository _repository;
  @override
  Stream<List<Offer>> call(String requestId) => _repository.watchForRequest(requestId);
}

final class WatchMyOffers implements StreamUseCase<List<Offer>, NoParams> {
  const WatchMyOffers(this._repository);
  final OfferRepository _repository;
  @override
  Stream<List<Offer>> call(NoParams params) => _repository.watchMine();
}

final class MakeOffer implements UseCase<void, NewOffer> {
  const MakeOffer(this._repository);
  final OfferRepository _repository;

  @override
  Future<Result<void>> call(NewOffer offer) async {
    final invalid = offer.validate();
    return invalid != null ? Err(invalid) : _repository.make(offer);
  }
}

final class AcceptOffer implements UseCase<void, String> {
  const AcceptOffer(this._repository);
  final OfferRepository _repository;
  @override
  Future<Result<void>> call(String offerId) => _repository.accept(offerId);
}

final class WithdrawOffer implements UseCase<void, String> {
  const WithdrawOffer(this._repository);
  final OfferRepository _repository;
  @override
  Future<Result<void>> call(String offerId) => _repository.withdraw(offerId);
}
