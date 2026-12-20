import 'package:flutter/widgets.dart';

import '../../features/auth/domain/entities/app_profile.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/map_location/presentation/widgets/nearby_section.dart';
import '../../features/profile/presentation/widgets/provider_overview_card.dart';
import '../../features/surplus_listings/presentation/widgets/surplus_entry_card.dart';
import '../../features/admin/presentation/widgets/admin_overview_card.dart';
import '../../features/donations/presentation/widgets/donations_entry_card.dart';
import '../../features/requests/presentation/widgets/requests_entry_card.dart';
import '../../features/map_location/presentation/widgets/set_location_card.dart';

/// Which feature sections each role's dashboard shows. Later phases add their sections here, nowhere else.
List<Widget> dashboardSections(AppProfile profile) => switch (profile.role) {
      UserRole.donor => const [RequestsEntryCard(role: UserRole.donor), SizedBox(height: 16), DonationsEntryCard(role: UserRole.donor), SizedBox(height: 16), SurplusEntryCard(), SizedBox(height: 16), NearbySection()],
      UserRole.candidate => [RequestsEntryCard(role: profile.role), const SizedBox(height: 16), DonationsEntryCard(role: profile.role), const SizedBox(height: 16), const SurplusEntryCard(), const SizedBox(height: 16), SetLocationCard(role: profile.role), const SizedBox(height: 16), const NearbySection()],
      UserRole.organization || UserRole.business => [
          const ProviderOverviewCard(),
          const SizedBox(height: 16),
          RequestsEntryCard(role: profile.role),
          const SizedBox(height: 16),
          const SurplusEntryCard(),
          const SizedBox(height: 16),
          SetLocationCard(role: profile.role),
          const SizedBox(height: 16),
          const NearbySection(),
        ],
      UserRole.admin => const [AdminOverviewCard(), SizedBox(height: 16), RequestsEntryCard(role: UserRole.admin), SizedBox(height: 16), SurplusEntryCard()],
    };
