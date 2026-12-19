import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/new_listing.dart';
import '../../domain/entities/surplus_listing.dart';
import '../../domain/repositories/surplus_repository.dart';
import '../datasources/surplus_remote_data_source.dart';

final class SurplusRepositoryImpl implements SurplusRepository {
  const SurplusRepositoryImpl(this._remote);
  final SurplusRemoteDataSource _remote;

  @override
  Stream<List<SurplusListing>> watchAvailable() => _remote.watchAvailable().handleError((Object e, StackTrace st) => throw mapException(e));

  @override
  Stream<List<SurplusListing>> watchMine() => _remote.watchMine().handleError((Object e, StackTrace st) => throw mapException(e));

  @override
  Future<Result<void>> create(NewListing listing) => guardCall(() => _remote.create(listing));

  @override
  Future<Result<void>> deactivate(String listingId) => guardCall(() => _remote.deactivate(listingId));
}
