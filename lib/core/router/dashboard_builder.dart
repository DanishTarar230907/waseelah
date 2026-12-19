import 'package:flutter/widgets.dart';

import '../../features/auth/domain/entities/app_profile.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/map_location/presentation/widgets/nearby_section.dart';
import '../../features/requests/presentation/widgets/requests_entry_card.dart';
import '../../features/map_location/presentation/widgets/set_location_card.dart';

/// Which feature sections each role's dashboard shows. Later phases add their sections here, nowhere else.
List<Widget> dashboardSections(AppProfile profile) => switch (profile.role) {
      UserRole.donor => const [RequestsEntryCard(role: UserRole.donor), SizedBox(height: 16), NearbySection()],
      UserRole.candidate || UserRole.organization || UserRole.business => [RequestsEntryCard(role: profile.role), const SizedBox(height: 16), SetLocationCard(role: profile.role), const SizedBox(height: 16), const NearbySection()],
      UserRole.admin => const [RequestsEntryCard(role: UserRole.admin)],
    };
