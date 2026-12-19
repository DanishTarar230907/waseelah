import 'package:equatable/equatable.dart';

import 'user_role.dart';

enum VerificationStatus {
  pending,
  approved,
  rejected;

  static VerificationStatus fromDb(String? v) => VerificationStatus.values.firstWhere((s) => s.name == v, orElse: () => VerificationStatus.pending);
}

/// The signed-in person (pure Dart; mapped from the `profiles` table by the data layer).
final class AppProfile extends Equatable {
  const AppProfile({
    required this.id,
    required this.fullName,
    required this.role,
    required this.verification,
    this.isBanned = false,
    this.sectorId,
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final UserRole role;
  final VerificationStatus verification;
  final bool isBanned;
  final String? sectorId;
  final String? avatarUrl;

  bool get isApproved => verification == VerificationStatus.approved;

  /// May post requests / respond to them (the database enforces the same rule through RLS).
  bool get canAct => isApproved && !isBanned;

  /// Must be held on the "waiting for approval" screen instead of a dashboard.
  bool get isBlocked => isBanned || (role.requiresVerification && !isApproved);

  AppProfile copyWith({String? fullName, VerificationStatus? verification, bool? isBanned, String? sectorId, String? avatarUrl}) => AppProfile(
        id: id,
        fullName: fullName ?? this.fullName,
        role: role,
        verification: verification ?? this.verification,
        isBanned: isBanned ?? this.isBanned,
        sectorId: sectorId ?? this.sectorId,
        avatarUrl: avatarUrl ?? this.avatarUrl,
      );

  @override
  List<Object?> get props => [id, fullName, role, verification, isBanned, sectorId, avatarUrl];
}
