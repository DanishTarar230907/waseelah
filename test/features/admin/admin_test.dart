import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waseelah/core/di/composition_root.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/admin/domain/entities/admin_entities.dart';
import 'package:waseelah/features/admin/domain/repositories/admin_repository.dart';
import 'package:waseelah/features/admin/domain/usecases/admin_usecases.dart';
import 'package:waseelah/features/admin/presentation/pages/reports_page.dart';
import 'package:waseelah/features/admin/presentation/pages/users_page.dart';
import 'package:waseelah/features/auth/domain/entities/app_profile.dart';
import 'package:waseelah/features/auth/domain/entities/user_role.dart';
import 'package:waseelah/features/reports/domain/entities/report.dart';
import 'package:waseelah/l10n/app_localizations.dart';

class MockAdminRepository extends Mock implements AdminRepository {}

AdminUser user({String id = 'u1', UserRole role = UserRole.candidate, VerificationStatus v = VerificationStatus.pending, bool banned = false, String name = 'Ali Khan'}) =>
    AdminUser(id: id, fullName: name, role: role, verification: v, isBanned: banned, createdAt: DateTime(2026));

AdminReport report({String id = 'r1', ReportStatus s = ReportStatus.open}) =>
    AdminReport(id: id, reporterName: 'Sara', target: ReportTarget.listing, targetId: 't1', reason: 'Spoiled food', status: s, createdAt: DateTime(2026));

void main() {
  setUpAll(() {
    registerFallbackValue(VerificationStatus.approved);
    registerFallbackValue(ReportStatus.reviewed);
  });

  group('use cases', () {
    late MockAdminRepository repo;
    setUp(() => repo = MockAdminRepository());

    test('approving forwards to the repository', () async {
      when(() => repo.setVerification('u1', VerificationStatus.approved)).thenAnswer((_) async => const Success(null));
      final r = await SetUserVerification(repo)((user: user(), status: VerificationStatus.approved));
      expect(r.isSuccess, isTrue);
    });

    test('admin accounts cannot be changed or banned from the app', () async {
      final admin = user(role: UserRole.admin);
      expect((await SetUserVerification(repo)((user: admin, status: VerificationStatus.rejected))).failureOrNull, isA<PermissionFailure>());
      expect((await SetUserBanned(repo)((user: admin, banned: true))).failureOrNull, isA<PermissionFailure>());
      verifyNever(() => repo.setBanned(any(), any()));
    });

    test('a report cannot be set back to open', () async {
      final r = await ResolveReport(repo)((report: report(), status: ReportStatus.open));
      expect(r.failureOrNull, isA<InvalidTransitionFailure>());
      verifyNever(() => repo.resolveReport(any(), any()));
    });

    test('stats are parsed from the admin_stats json', () {
      final s = AdminStats.fromJson({'pending_verifications': 3, 'open_requests': 4, 'distributed_requests': 5, 'people_served': 60, 'open_reports': 1, 'active_listings': 2});
      expect(s.pendingVerifications, 3);
      expect(s.peopleServed, 60);
      expect(s.activeListings, 2);
    });
  });

  group('pages', () {
    Future<MockAdminRepository> pump(WidgetTester tester, Widget page, {List<AdminUser> users = const [], List<AdminReport> reports = const []}) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = MockAdminRepository();
      when(() => repo.watchUsers(pendingOnly: any(named: 'pendingOnly'))).thenAnswer((_) => Stream.value(users));
      when(() => repo.watchReports()).thenAnswer((_) => Stream.value(reports));
      when(() => repo.stats()).thenAnswer((_) async => const Err(ServerFailure()));
      when(() => repo.setVerification(any(), any())).thenAnswer((_) async => const Success(null));
      when(() => repo.setBanned(any(), any())).thenAnswer((_) async => const Success(null));
      when(() => repo.resolveReport(any(), any())).thenAnswer((_) async => const Success(null));
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs), adminRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate], supportedLocales: AppLocalizations.supportedLocales, home: page),
      ));
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('approval queue approves and rejects', (tester) async {
      final repo = await pump(tester, const UsersPage(pendingOnly: true), users: [user()]);
      expect(find.text('Ali Khan'), findsOneWidget);
      await tester.tap(find.byKey(const Key('approve-u1')));
      await tester.pumpAndSettle();
      verify(() => repo.setVerification('u1', VerificationStatus.approved)).called(1);
      await tester.tap(find.byKey(const Key('reject-u1')));
      await tester.pumpAndSettle();
      verify(() => repo.setVerification('u1', VerificationStatus.rejected)).called(1);
    });

    testWidgets('empty approval queue', (tester) async {
      await pump(tester, const UsersPage(pendingOnly: true));
      expect(find.text('Nobody is waiting for approval.'), findsOneWidget);
    });

    testWidgets('users page bans and filters by name', (tester) async {
      final repo = await pump(tester, const UsersPage(), users: [user(v: VerificationStatus.approved), user(id: 'u2', name: 'Zainab')]);
      await tester.enterText(find.byType(TextField), 'zain');
      await tester.pump();
      expect(find.text('Ali Khan'), findsNothing);
      expect(find.text('Zainab'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ban-u2')));
      await tester.pumpAndSettle();
      verify(() => repo.setBanned('u2', true)).called(1);
    });

    testWidgets('admins in the list have no action buttons', (tester) async {
      await pump(tester, const UsersPage(), users: [user(id: 'a1', role: UserRole.admin, v: VerificationStatus.approved)]);
      expect(find.byKey(const Key('ban-a1')), findsNothing);
    });

    testWidgets('reports can be marked reviewed', (tester) async {
      final repo = await pump(tester, const ReportsPage(), reports: [report()]);
      expect(find.text('Spoiled food'), findsOneWidget);
      await tester.tap(find.byKey(const Key('review-r1')));
      await tester.pumpAndSettle();
      verify(() => repo.resolveReport('r1', ReportStatus.reviewed)).called(1);
    });

    testWidgets('resolved reports show no action buttons', (tester) async {
      await pump(tester, const ReportsPage(), reports: [report(s: ReportStatus.reviewed)]);
      expect(find.byKey(const Key('review-r1')), findsNothing);
    });
  });
}
