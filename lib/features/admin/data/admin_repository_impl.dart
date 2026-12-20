import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/live_query.dart';
import '../../../core/network/supabase_guard.dart';
import '../../../core/result/result.dart';
import '../../auth/domain/entities/app_profile.dart';
import '../../auth/domain/entities/user_role.dart';
import '../../reports/domain/entities/report.dart';
import '../domain/entities/admin_entities.dart';
import '../domain/repositories/admin_repository.dart';

final class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._client);
  final SupabaseClient _client;

  static AdminUser userFromJson(Map<String, dynamic> j) => AdminUser(
        id: j['id'] as String,
        fullName: (j['full_name'] as String?) ?? '',
        role: UserRole.fromDb(j['role'] as String?),
        verification: VerificationStatus.fromDb(j['verification'] as String?),
        isBanned: (j['is_banned'] as bool?) ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
        sectorCode: j['sector_code'] as String?,
        orgName: j['org_name'] as String?,
      );

  static AdminReport reportFromJson(Map<String, dynamic> j) => AdminReport(
        id: j['id'] as String,
        reporterName: (j['reporter_name'] as String?) ?? '',
        target: ReportTarget.fromDb(j['target_type'] as String?),
        targetId: j['target_id'] as String,
        reason: (j['reason'] as String?) ?? '',
        status: ReportStatus.fromDb(j['status'] as String?),
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  @override
  Future<Result<AdminStats>> stats() => guardCall(() async => AdminStats.fromJson(Map<String, dynamic>.from(await _client.rpc('admin_stats') as Map)));

  @override
  Stream<List<AdminUser>> watchUsers({bool pendingOnly = false}) => liveQuery(
        _client,
        sources: const [LiveSource('profiles')],
        fetch: () async {
          var q = _client.from('admin_users_view').select();
          if (pendingOnly) q = q.eq('verification', 'pending').neq('role', 'donor');
          final rows = await q.order('created_at', ascending: false).limit(200) as List;
          return rows.cast<Map<String, dynamic>>().map(userFromJson).toList();
        },
      ).handleError((Object e, StackTrace st) => throw mapException(e));

  @override
  Stream<List<AdminReport>> watchReports() => liveQuery(
        _client,
        sources: const [LiveSource('reports')],
        fetch: () async {
          final rows = await _client.from('admin_reports_view').select().order('created_at', ascending: false).limit(200) as List;
          return rows.cast<Map<String, dynamic>>().map(reportFromJson).toList();
        },
      ).handleError((Object e, StackTrace st) => throw mapException(e));

  @override
  Future<Result<void>> setVerification(String userId, VerificationStatus status) =>
      guardCall(() async => _client.rpc('admin_set_verification', params: {'p_user': userId, 'p_status': status.name}));

  @override
  Future<Result<void>> setBanned(String userId, bool banned) => guardCall(() async => _client.rpc('admin_set_banned', params: {'p_user': userId, 'p_banned': banned}));

  @override
  Future<Result<void>> resolveReport(String reportId, ReportStatus status) => guardCall(() async => _client.rpc('resolve_report', params: {'p_id': reportId, 'p_status': status.name}));
}
