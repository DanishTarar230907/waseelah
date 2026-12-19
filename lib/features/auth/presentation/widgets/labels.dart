import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../profile/domain/entities/provider_type.dart';
import '../../domain/entities/user_role.dart';

/// Localised display names (kept out of the domain layer).
String roleLabel(AppLocalizations l, UserRole role) => switch (role) {
      UserRole.donor => l.roleDonor,
      UserRole.candidate => l.roleCandidate,
      UserRole.organization => l.roleOrganization,
      UserRole.business => l.roleBusiness,
      UserRole.admin => l.roleAdmin,
    };

String roleHint(AppLocalizations l, UserRole role) => switch (role) {
      UserRole.donor => l.roleDonorHint,
      UserRole.candidate => l.roleCandidateHint,
      UserRole.organization => l.roleOrganizationHint,
      UserRole.business => l.roleBusinessHint,
      UserRole.admin => '',
    };

String providerTypeLabel(AppLocalizations l, ProviderType t) => switch (t) {
      ProviderType.ngo => l.typeNgo,
      ProviderType.trust => l.typeTrust,
      ProviderType.soupKitchen => l.typeSoupKitchen,
      ProviderType.bakery => l.typeBakery,
      ProviderType.mart => l.typeMart,
      ProviderType.foodChain => l.typeFoodChain,
      ProviderType.hotel => l.typeHotel,
      ProviderType.other => l.typeOther,
    };

IconData roleIcon(UserRole role) => switch (role) {
      UserRole.donor => Icons.volunteer_activism_outlined,
      UserRole.candidate => Icons.diversity_3_outlined,
      UserRole.organization => Icons.apartment_outlined,
      UserRole.business => Icons.storefront_outlined,
      UserRole.admin => Icons.admin_panel_settings_outlined,
    };
