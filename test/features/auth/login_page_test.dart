import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waseelah/core/di/composition_root.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/auth/presentation/pages/login_page.dart';
import 'package:waseelah/l10n/app_localizations.dart';

import '../../support/fakes.dart';

Future<MockAuthRepository> pumpLogin(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = MockAuthRepository();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs), authRepositoryProvider.overrideWithValue(repo)],
    child: const MaterialApp(
      localizationsDelegates: [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      home: LoginPage(),
    ),
  ));
  return repo;
}

void main() {
  testWidgets('shows validation feedback and never calls the backend for a bad email', (tester) async {
    final repo = await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login-email')), 'not-an-email');
    await tester.enterText(find.byKey(const Key('login-password')), 'secret');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    verifyNever(() => repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')));
  });

  testWidgets('submits trimmed credentials through the use case', (tester) async {
    final repo = await pumpLogin(tester);
    when(() => repo.signInWithEmail(email: 'a@b.co', password: 'secret1')).thenAnswer((_) async => const Success(null));
    await tester.enterText(find.byKey(const Key('login-email')), ' a@b.co ');
    await tester.enterText(find.byKey(const Key('login-password')), 'secret1');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    verify(() => repo.signInWithEmail(email: 'a@b.co', password: 'secret1')).called(1);
  });

  testWidgets('shows the server error and re-enables the button after a failed sign-in', (tester) async {
    final repo = await pumpLogin(tester);
    when(() => repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password'))).thenAnswer((_) async => const Err(AuthFailure('Wrong email or password.')));
    await tester.enterText(find.byKey(const Key('login-email')), 'a@b.co');
    await tester.enterText(find.byKey(const Key('login-password')), 'bad');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Wrong email or password.'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.descendant(of: find.byKey(const Key('login-submit')), matching: find.byType(FilledButton)));
    expect(button.onPressed, isNotNull, reason: 'button must recover after a failure');
  });
}
