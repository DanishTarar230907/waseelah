import '../../../../core/result/result.dart';
import '../entities/sector.dart';

abstract interface class SectorRepository {
  /// Remote first; falls back to the last cached list when offline.
  Future<Result<List<Sector>>> getSectors();
}
