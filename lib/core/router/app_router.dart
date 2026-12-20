import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/app_profile.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/pending_approval_page.dart';
import '../../features/auth/presentation/pages/phone_login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/profile/presentation/pages/role_dashboard_page.dart';
import '../../features/map_location/presentation/providers/location_providers.dart';
import '../../features/requests/presentation/pages/create_request_page.dart';
import '../../features/requests/presentation/pages/request_detail_page.dart';
import '../../features/requests/presentation/pages/requests_feed_page.dart';
import '../../features/offers/presentation/pages/my_offers_page.dart';
import '../../features/surplus_listings/presentation/pages/create_listing_page.dart';
import '../../features/surplus_listings/presentation/pages/surplus_feed_page.dart';
import '../../features/admin/presentation/pages/reports_page.dart';
import '../../features/admin/presentation/pages/users_page.dart';
import '../../features/donations/presentation/pages/donations_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/admin/presentation/providers/admin_providers.dart';
import 'dashboard_builder.dart';
import 'route_guard.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  AppProfile? currentProfile() => ref.read(sessionProvider).value;

  SessionStatus status() {
    final s = ref.read(sessionProvider);
    if (s.isLoading && !s.hasValue) return SessionStatus.loading;
    return s.value == null ? SessionStatus.signedOut : SessionStatus.signedIn;
  }

  Widget dashboard() => Consumer(builder: (context, ref, _) {
        final profile = ref.watch(sessionProvider).value;
        return profile == null ? const SizedBox.shrink() : RoleDashboardPage(
              profile: profile,
              sections: dashboardSections(profile),
              onRefresh: () async {
                ref.invalidate(nearbyProvider);
                ref.invalidate(adminStatsProvider);
                if (profile.role != UserRole.admin) await ref.read(userLocationProvider.notifier).useDeviceLocation();
              },
            );
      });

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(status: status(), profile: currentProfile(), location: state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const Scaffold(body: Center(child: CircularProgressIndicator()))),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage(), routes: [GoRoute(path: 'phone', builder: (_, _) => const PhoneLoginPage())]),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: Routes.pending,
        builder: (_, _) => Consumer(builder: (context, ref, _) {
          final profile = ref.watch(sessionProvider).value;
          return profile == null ? const SizedBox.shrink() : PendingApprovalPage(profile: profile);
        }),
      ),
      GoRoute(
        path: '/requests',
        builder: (_, _) => const RequestsFeedPage(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const CreateRequestPage()),
          GoRoute(path: 'mine', builder: (_, _) => const RequestsFeedPage(mine: true)),
          GoRoute(path: ':id', builder: (_, state) => RequestDetailPage(requestId: state.pathParameters['id']!)),
        ],
      ),
      GoRoute(path: '/offers', builder: (_, _) => const MyOffersPage()),
      GoRoute(
        path: '/surplus',
        builder: (_, _) => const SurplusFeedPage(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const CreateListingPage()),
          GoRoute(path: 'mine', builder: (_, _) => const SurplusFeedPage(mine: true)),
        ],
      ),
      GoRoute(path: '/donations', builder: (_, _) => const DonationsPage()),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsPage()),
      GoRoute(path: '/admin/verifications', builder: (_, _) => const UsersPage(pendingOnly: true)),
      GoRoute(path: '/admin/users', builder: (_, _) => const UsersPage()),
      GoRoute(path: '/admin/reports', builder: (_, _) => const ReportsPage()),
      for (final role in UserRole.values) GoRoute(path: role.homeRoute, builder: (_, _) => dashboard()),
    ],
  );
});
