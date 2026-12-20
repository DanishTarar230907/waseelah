import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';

/// Matches the Postgres `report_target` enum.
enum ReportTarget {
  request,
  candidate,
  provider,
  listing;

  static ReportTarget fromDb(String? v) => ReportTarget.values.firstWhere((t) => t.name == v, orElse: () => ReportTarget.request);
}

enum ReportStatus {
  open,
  reviewed,
  dismissed;

  static ReportStatus fromDb(String? v) => ReportStatus.values.firstWhere((s) => s.name == v, orElse: () => ReportStatus.open);
}

final class NewReport extends Equatable {
  const NewReport({required this.target, required this.targetId, required this.reason});
  final ReportTarget target;
  final String targetId;
  final String reason;

  ValidationFailure? validate() {
    final r = reason.trim();
    if (targetId.isEmpty) return const ValidationFailure('Nothing to report.');
    if (r.length < 5) return const ValidationFailure('Please describe the problem (at least 5 characters).');
    if (r.length > 500) return const ValidationFailure('The description is too long (max 500 characters).');
    return null;
  }

  @override
  List<Object?> get props => [target, targetId, reason];
}
