import '../../../../core/result/result.dart';
import '../../../auth/domain/entities/app_profile.dart';
import '../../../reports/domain/entities/report.dart';
import '../entities/admin_entities.dart';

abstract interface class AdminRepository {
  Future<Result<AdminStats>> stats();

  /// All users (newest first); pass [pendingOnly] for the verification queue. Live.
  Stream<List<AdminUser>> watchUsers({bool pendingOnly = false});

  Stream<List<AdminReport>> watchReports();

  Future<Result<void>> setVerification(String userId, VerificationStatus status);
  Future<Result<void>> setBanned(String userId, bool banned);
  Future<Result<void>> resolveReport(String reportId, ReportStatus status);
}
