import '../../features/auth/domain/entities/app_profile.dart';

/// Pure routing rules (no Flutter) so the role guard can be unit-tested.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const phoneLogin = '/login/phone';
  static const register = '/register';
  static const pending = '/pending';

  /// Screens every signed-in user may open (feature pages register their shared detail routes here).
  static const sharedPrefixes = ['/requests', '/offers', '/surplus', '/donations', '/profile', '/notifications', '/sectors'];
}

enum SessionStatus { loading, signedOut, signedIn }

/// Returns the location the user must be redirected to, or null to stay on [location].
String? resolveRedirect({required SessionStatus status, required AppProfile? profile, required String location}) {
  final onAuthPage = location == Routes.login || location.startsWith('${Routes.login}/') || location == Routes.register;

  switch (status) {
    case SessionStatus.loading:
      return location == Routes.splash ? null : Routes.splash;
    case SessionStatus.signedOut:
      return onAuthPage ? null : Routes.login;
    case SessionStatus.signedIn:
      final p = profile!;
      if (p.isBlocked) return location == Routes.pending ? null : Routes.pending;
      final home = p.role.homeRoute;
      if (onAuthPage || location == Routes.splash || location == Routes.pending || location == '/') return home;
      final allowed = location.startsWith(home) || Routes.sharedPrefixes.any(location.startsWith);
      return allowed ? null : home; // each role is confined to its own subtree
  }
}
