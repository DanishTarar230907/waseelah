import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/new_offer.dart';
import '../../domain/entities/offer.dart';
import '../../domain/repositories/offer_repository.dart';
import '../datasources/offer_remote_data_source.dart';

final class OfferRepositoryImpl implements OfferRepository {
  const OfferRepositoryImpl(this._remote);
  final OfferRemoteDataSource _remote;

  @override
  Stream<List<Offer>> watchForRequest(String requestId) => _mapErrors(_remote.watchForRequest(requestId));

  @override
  Stream<List<Offer>> watchMine() => _mapErrors(_remote.watchMine());

  @override
  Future<Result<void>> make(NewOffer offer) => guardCall(() => _remote.make(offer));

  @override
  Future<Result<void>> accept(String offerId) => guardCall(() => _remote.accept(offerId));

  @override
  Future<Result<void>> withdraw(String offerId) => guardCall(() => _remote.withdraw(offerId));

  Stream<T> _mapErrors<T>(Stream<T> source) => source.handleError((Object e, StackTrace st) => throw mapException(e));
}
