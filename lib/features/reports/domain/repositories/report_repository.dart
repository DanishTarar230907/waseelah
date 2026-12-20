import '../../../../core/result/result.dart';
import '../entities/report.dart';

abstract interface class ReportRepository {
  Future<Result<void>> submit(NewReport report);
}
