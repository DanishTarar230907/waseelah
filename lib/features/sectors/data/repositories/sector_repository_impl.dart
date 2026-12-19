import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/sector.dart';
import '../../domain/repositories/sector_repository.dart';
import '../datasources/sector_data_sources.dart';

final class SectorRepositoryImpl implements SectorRepository {
  const SectorRepositoryImpl(this._remote, this._local);
  final SectorRemoteDataSource _remote;
  final SectorLocalDataSource _local;

  @override
  Future<Result<List<Sector>>> getSectors() async {
    final remote = await guardCall(_remote.fetchSectors);
    switch (remote) {
      case Success(:final value):
        await _local.writeCache(value);
        return Success(value.map((m) => m.toEntity()).toList());
      case Err(:final failure):
        final cached = _local.readCached();
        if (cached != null && cached.isNotEmpty) return Success(cached.map((m) => m.toEntity()).toList());
        return Err(failure);
    }
  }
}
