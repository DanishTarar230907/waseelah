import 'package:equatable/equatable.dart';

import '../../../profile/domain/entities/provider_type.dart';
import 'user_role.dart';

/// Everything collected on the registration screen.
final class SignUpData extends Equatable {
  const SignUpData({
    required this.email,
    required this.password,
    required this.fullName,
    required this.role,
    this.phone,
    this.sectorId,
    this.orgName,
    this.providerType,
  });

  final String email;
  final String password;
  final String fullName;
  final UserRole role;
  final String? phone;
  final String? sectorId;
  final String? orgName;
  final ProviderType? providerType;

  @override
  List<Object?> get props => [email, password, fullName, role, phone, sectorId, orgName, providerType];
}
