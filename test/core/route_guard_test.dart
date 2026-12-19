import 'package:flutter_test/flutter_test.dart';
import 'package:waseelah/core/router/route_guard.dart';
import 'package:waseelah/features/auth/domain/entities/app_profile.dart';
import 'package:waseelah/features/auth/domain/entities/user_role.dart';

import '../support/fakes.dart';

String? redirect(SessionStatus s, String loc, [AppProfile? p]) => resolveRedirect(status: s, profile: p, location: loc);

void main() {
  test('while the session loads everything goes to the splash screen', () {
    expect(redirect(SessionStatus.loading, '/login'), Routes.splash);
    expect(redirect(SessionStatus.loading, Routes.splash), isNull);
  });

  test('signed-out users can only see login / register', () {
    expect(redirect(SessionStatus.signedOut, '/candidate'), Routes.login);
    expect(redirect(SessionStatus.signedOut, Routes.login), isNull);
    expect(redirect(SessionStatus.signedOut, Routes.phoneLogin), isNull);
    expect(redirect(SessionStatus.signedOut, Routes.register), isNull);
  });

  for (final role in UserRole.values) {
    test('${role.name}: signing in lands on its own dashboard and cannot open another role\'s area', () {
      final p = profile(role: role);
      expect(redirect(SessionStatus.signedIn, Routes.login, p), role.homeRoute);
      expect(redirect(SessionStatus.signedIn, Routes.splash, p), role.homeRoute);
      expect(redirect(SessionStatus.signedIn, role.homeRoute, p), isNull);
      for (final other in UserRole.values.where((r) => r != role)) {
        expect(redirect(SessionStatus.signedIn, '${other.homeRoute}/anything', p), role.homeRoute, reason: 'blocked from ${other.name}');
      }
      expect(redirect(SessionStatus.signedIn, '/requests/42', p), isNull, reason: 'shared pages stay reachable');
    });
  }

  test('unapproved candidates and providers are held on the pending screen', () {
    for (final role in [UserRole.candidate, UserRole.organization, UserRole.business]) {
      final p = profile(role: role, verification: VerificationStatus.pending);
      expect(redirect(SessionStatus.signedIn, role.homeRoute, p), Routes.pending);
      expect(redirect(SessionStatus.signedIn, Routes.pending, p), isNull);
    }
  });

  test('rejected users stay blocked; approved users leave the pending screen', () {
    expect(redirect(SessionStatus.signedIn, '/candidate', profile(role: UserRole.candidate, verification: VerificationStatus.rejected)), Routes.pending);
    expect(redirect(SessionStatus.signedIn, Routes.pending, profile(role: UserRole.candidate)), '/candidate');
  });

  test('banned users are blocked whatever their role', () {
    expect(redirect(SessionStatus.signedIn, '/donor', profile(banned: true)), Routes.pending);
    expect(redirect(SessionStatus.signedIn, '/admin', profile(role: UserRole.admin, banned: true)), Routes.pending);
  });

  test('donors need no approval', () {
    expect(redirect(SessionStatus.signedIn, Routes.login, profile(verification: VerificationStatus.pending)), '/donor');
  });
}
