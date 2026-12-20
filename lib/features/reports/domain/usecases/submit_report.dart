import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/report.dart';
import '../repositories/report_repository.dart';

final class SubmitReport implements UseCase<void, NewReport> {
  const SubmitReport(this._repository);
  final ReportRepository _repository;

  @override
  Future<Result<void>> call(NewReport report) async {
    final invalid = report.validate();
    return invalid != null ? Err(invalid) : _repository.submit(report);
  }
}
