import 'package:flutter/widgets.dart';

import '../../features/auth/domain/entities/app_profile.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/map_location/presentation/widgets/nearby_section.dart';
import '../../features/map_location/presentation/widgets/set_location_card.dart';

/// Which feature sections each role's dashboard shows. Later phases add their sections here, nowhere else.
List<Widget> dashboardSections(AppProfile profile) => switch (profile.role) {
      UserRole.donor => const [NearbySection()],
      UserRole.candidate || UserRole.organization || UserRole.business => [SetLocationCard(role: profile.role), const SizedBox(height: 16), const NearbySection()],
      UserRole.admin => const [],
    };
