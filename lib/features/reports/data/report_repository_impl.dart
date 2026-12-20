import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_guard.dart';
import '../../../core/result/result.dart';
import '../domain/entities/report.dart';
import '../domain/repositories/report_repository.dart';

final class SupabaseReportRepository implements ReportRepository {
  const SupabaseReportRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<Result<void>> submit(NewReport r) => guardCall(() async {
        await _client.rpc('submit_report', params: {'p_type': r.target.name, 'p_target': r.targetId, 'p_reason': r.reason.trim()});
      });
}
