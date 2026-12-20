import 'package:equatable/equatable.dart';

import '../../../auth/domain/entities/app_profile.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../reports/domain/entities/report.dart';

/// Result of `admin_stats()`.
final class AdminStats extends Equatable {
  const AdminStats({required this.pendingVerifications, required this.openRequests, required this.distributedRequests, required this.peopleServed, required this.openReports, required this.activeListings});

  factory AdminStats.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return AdminStats(
      pendingVerifications: n('pending_verifications'),
      openRequests: n('open_requests'),
      distributedRequests: n('distributed_requests'),
      peopleServed: n('people_served'),
      openReports: n('open_reports'),
      activeListings: n('active_listings'),
    );
  }

  final int pendingVerifications;
  final int openRequests;
  final int distributedRequests;
  final int peopleServed;
  final int openReports;
  final int activeListings;

  @override
  List<Object?> get props => [pendingVerifications, openRequests, distributedRequests, peopleServed, openReports, activeListings];
}

/// Row of `admin_users_view`.
final class AdminUser extends Equatable {
  const AdminUser({required this.id, required this.fullName, required this.role, required this.verification, required this.isBanned, required this.createdAt, this.sectorCode, this.orgName});

  final String id;
  final String fullName;
  final UserRole role;
  final VerificationStatus verification;
  final bool isBanned;
  final DateTime createdAt;
  final String? sectorCode;
  final String? orgName;

  String get displayName => (orgName != null && orgName!.isNotEmpty) ? orgName! : fullName;

  @override
  List<Object?> get props => [id, fullName, role, verification, isBanned, createdAt, sectorCode, orgName];
}

/// Row of `admin_reports_view`.
final class AdminReport extends Equatable {
  const AdminReport({required this.id, required this.reporterName, required this.target, required this.targetId, required this.reason, required this.status, required this.createdAt});

  final String id;
  final String reporterName;
  final ReportTarget target;
  final String targetId;
  final String reason;
  final ReportStatus status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, reporterName, target, targetId, reason, status, createdAt];
}
