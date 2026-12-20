import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../auth/domain/entities/app_profile.dart';
import '../../../reports/domain/entities/report.dart';
import '../../domain/entities/admin_entities.dart';

/// Refetched on pull-to-refresh and whenever the pages invalidate it after an action.
final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) async {
  final result = await ref.watch(getAdminStatsProvider)(const NoParams());
  return result.when(success: (v) => v, failure: (f) => throw f);
});

final pendingUsersProvider = StreamProvider.autoDispose<List<AdminUser>>((ref) => ref.watch(watchAdminUsersProvider)(true));
final allUsersProvider = StreamProvider.autoDispose<List<AdminUser>>((ref) => ref.watch(watchAdminUsersProvider)(false));
final adminReportsProvider = StreamProvider.autoDispose<List<AdminReport>>((ref) => ref.watch(watchAdminReportsProvider)(const NoParams()));

class AdminActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    if (result.isSuccess) ref.invalidate(adminStatsProvider);
    return result;
  }

  Future<Result<void>> setVerification(AdminUser user, VerificationStatus status) => _run(() => ref.read(setUserVerificationProvider)((user: user, status: status)));
  Future<Result<void>> setBanned(AdminUser user, bool banned) => _run(() => ref.read(setUserBannedProvider)((user: user, banned: banned)));
  Future<Result<void>> resolve(AdminReport report, ReportStatus status) => _run(() => ref.read(resolveReportProvider)((report: report, status: status)));
}

final adminActionsProvider = AsyncNotifierProvider<AdminActions, void>(AdminActions.new);
