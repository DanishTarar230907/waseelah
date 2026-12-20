import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/donation_offer.dart';
import '../entities/donation_state_machine.dart';
import '../entities/new_donation_offer.dart';
import '../repositories/donation_repository.dart';

final class WatchMyDonations implements StreamUseCase<List<DonationOffer>, NoParams> {
  const WatchMyDonations(this._repository);
  final DonationRepository _repository;
  @override
  Stream<List<DonationOffer>> call(NoParams params) => _repository.watchMine();
}

final class CreateDonationOffer implements UseCase<void, NewDonationOffer> {
  const CreateDonationOffer(this._repository);
  final DonationRepository _repository;

  @override
  Future<Result<void>> call(NewDonationOffer offer) async {
    final invalid = offer.validate();
    return invalid != null ? Err(invalid) : _repository.create(offer);
  }
}

final class RespondParams {
  const RespondParams({required this.offer, required this.to});
  final DonationOffer offer;
  final DonationStatus to;
}

/// Accept / decline / complete / cancel. Illegal moves are rejected before any network call.
final class RespondDonationOffer implements UseCase<void, RespondParams> {
  const RespondDonationOffer(this._repository);
  final DonationRepository _repository;

  @override
  Future<Result<void>> call(RespondParams p) {
    if (!DonationStateMachine.canTransition(p.offer.status, p.to)) {
      return Future.value(Err(InvalidTransitionFailure('A ${p.offer.status.name} donation offer cannot become ${p.to.name}.')));
    }
    return _repository.respond(p.offer.id, p.to);
  }
}
