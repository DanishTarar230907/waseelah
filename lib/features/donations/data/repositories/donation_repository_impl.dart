import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/donation_offer.dart';
import '../../domain/entities/new_donation_offer.dart';
import '../../domain/repositories/donation_repository.dart';
import '../datasources/donation_remote_data_source.dart';

final class DonationRepositoryImpl implements DonationRepository {
  const DonationRepositoryImpl(this._remote);
  final DonationRemoteDataSource _remote;

  @override
  Stream<List<DonationOffer>> watchMine() => _remote.watchMine().handleError((Object e, StackTrace st) => throw mapException(e));

  @override
  Future<Result<void>> create(NewDonationOffer offer) => guardCall(() => _remote.create(offer));

  @override
  Future<Result<void>> respond(String offerId, DonationStatus to) => guardCall(() => _remote.respond(offerId, to));
}
