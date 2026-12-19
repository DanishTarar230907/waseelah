import '../../domain/entities/app_profile.dart';
import '../../domain/entities/user_role.dart';

/// DTO for a row of the `profiles` table.
final class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.role,
    required this.verification,
    required this.isBanned,
    this.sectorId,
    this.avatarUrl,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        id: json['id'] as String,
        fullName: (json['full_name'] as String?) ?? '',
        role: json['role'] as String? ?? 'donor',
        verification: json['verification'] as String? ?? 'pending',
        isBanned: (json['is_banned'] as bool?) ?? false,
        sectorId: json['sector_id'] as String?,
        avatarUrl: json['avatar_url'] as String?,
      );

  final String id;
  final String fullName;
  final String role;
  final String verification;
  final bool isBanned;
  final String? sectorId;
  final String? avatarUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'role': role,
        'verification': verification,
        'is_banned': isBanned,
        'sector_id': sectorId,
        'avatar_url': avatarUrl,
      };

  AppProfile toEntity() => AppProfile(
        id: id,
        fullName: fullName,
        role: UserRole.fromDb(role),
        verification: VerificationStatus.fromDb(verification),
        isBanned: isBanned,
        sectorId: sectorId,
        avatarUrl: avatarUrl,
      );
}
