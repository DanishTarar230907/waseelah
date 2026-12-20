import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../auth/domain/entities/app_profile.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../reports/domain/entities/report.dart';
import '../entities/admin_entities.dart';
import '../repositories/admin_repository.dart';

final class GetAdminStats implements UseCase<AdminStats, NoParams> {
  const GetAdminStats(this._repository);
  final AdminRepository _repository;
  @override
  Future<Result<AdminStats>> call(NoParams params) => _repository.stats();
}

final class WatchAdminUsers implements StreamUseCase<List<AdminUser>, bool> {
  const WatchAdminUsers(this._repository);
  final AdminRepository _repository;

  /// Parameter: `true` for the pending-verification queue only.
  @override
  Stream<List<AdminUser>> call(bool pendingOnly) => _repository.watchUsers(pendingOnly: pendingOnly);
}

final class WatchAdminReports implements StreamUseCase<List<AdminReport>, NoParams> {
  const WatchAdminReports(this._repository);
  final AdminRepository _repository;
  @override
  Stream<List<AdminReport>> call(NoParams params) => _repository.watchReports();
}

final class SetUserVerification implements UseCase<void, ({AdminUser user, VerificationStatus status})> {
  const SetUserVerification(this._repository);
  final AdminRepository _repository;

  @override
  Future<Result<void>> call(({AdminUser user, VerificationStatus status}) p) {
    if (p.user.role == UserRole.admin) return Future.value(const Err(PermissionFailure('Administrator accounts cannot be changed here.')));
    return _repository.setVerification(p.user.id, p.status);
  }
}

final class SetUserBanned implements UseCase<void, ({AdminUser user, bool banned})> {
  const SetUserBanned(this._repository);
  final AdminRepository _repository;

  @override
  Future<Result<void>> call(({AdminUser user, bool banned}) p) {
    if (p.user.role == UserRole.admin) return Future.value(const Err(PermissionFailure('Administrator accounts cannot be banned.')));
    return _repository.setBanned(p.user.id, p.banned);
  }
}

final class ResolveReport implements UseCase<void, ({AdminReport report, ReportStatus status})> {
  const ResolveReport(this._repository);
  final AdminRepository _repository;

  @override
  Future<Result<void>> call(({AdminReport report, ReportStatus status}) p) {
    if (p.status == ReportStatus.open) return Future.value(const Err(InvalidTransitionFailure('A report can only be marked reviewed or dismissed.')));
    return _repository.resolveReport(p.report.id, p.status);
  }
}
