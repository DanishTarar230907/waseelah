import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/core/usecase/usecase.dart';
import 'package:waseelah/features/auth/domain/entities/sign_up_data.dart';
import 'package:waseelah/features/auth/domain/entities/user_role.dart';
import 'package:waseelah/features/auth/domain/usecases/auth_usecases.dart';
import 'package:waseelah/features/profile/domain/entities/provider_type.dart';

import '../../support/fakes.dart';

void main() {
  late MockAuthRepository auth;
  late MockSessionRepository session;

  setUp(() {
    auth = MockAuthRepository();
    session = MockSessionRepository();
  });

  SignUpData data({UserRole role = UserRole.donor, String email = 'a@b.co', String password = 'password1', String name = 'Ali', String? sector, String? org, ProviderType? type}) =>
      SignUpData(email: email, password: password, fullName: name, role: role, sectorId: sector, orgName: org, providerType: type);

  group('SignInWithEmail', () {
    test('rejects a malformed email without calling the repository', () async {
      final r = await SignInWithEmail(auth)(const SignInParams(email: 'nope', password: 'x'));
      expect(r.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => auth.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')));
    });

    test('rejects an empty password', () async {
      final r = await SignInWithEmail(auth)(const SignInParams(email: 'a@b.co', password: ''));
      expect(r.failureOrNull, isA<ValidationFailure>());
    });

    test('delegates a valid sign-in (trimming the email) and returns the repository result', () async {
      when(() => auth.signInWithEmail(email: 'a@b.co', password: 'pw')).thenAnswer((_) async => const Success(null));
      final r = await SignInWithEmail(auth)(const SignInParams(email: ' a@b.co ', password: 'pw'));
      expect(r.isSuccess, isTrue);
      verify(() => auth.signInWithEmail(email: 'a@b.co', password: 'pw')).called(1);
    });

    test('passes repository failures through unchanged', () async {
      when(() => auth.signInWithEmail(email: any(named: 'email'), password: any(named: 'password'))).thenAnswer((_) async => const Err(AuthFailure('Wrong email or password.')));
      final r = await SignInWithEmail(auth)(const SignInParams(email: 'a@b.co', password: 'bad'));
      expect(r.failureOrNull, const AuthFailure('Wrong email or password.'));
    });
  });

  group('SignUpUser', () {
    setUpAll(() => registerFallbackValue(data()));

    test('donor with valid data is submitted', () async {
      when(() => auth.signUp(any())).thenAnswer((_) async => const Success(true));
      final r = await SignUpUser(auth)(data());
      expect(r.valueOrNull, isTrue);
    });

    test('short password is rejected', () async {
      final r = await SignUpUser(auth)(data(password: '123'));
      expect(r.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => auth.signUp(any()));
    });

    test('admin can never be chosen at sign-up', () async {
      final r = await SignUpUser(auth)(data(role: UserRole.admin));
      expect(r.failureOrNull, isA<PermissionFailure>());
      verifyNever(() => auth.signUp(any()));
    });

    test('candidate must pick a sector', () async {
      final r = await SignUpUser(auth)(data(role: UserRole.candidate));
      expect(r.failureOrNull, isA<ValidationFailure>());
    });

    test('providers must give an organization name', () async {
      for (final role in [UserRole.organization, UserRole.business]) {
        final r = await SignUpUser(auth)(data(role: role, org: ' '));
        expect(r.failureOrNull, isA<ValidationFailure>(), reason: role.name);
      }
    });

    test('candidate with a sector is accepted', () async {
      when(() => auth.signUp(any())).thenAnswer((_) async => const Success(false));
      final r = await SignUpUser(auth)(data(role: UserRole.candidate, sector: 'sector-1'));
      expect(r.valueOrNull, isFalse); // email confirmation still pending
    });
  });

  group('phone OTP', () {
    test('rejects an invalid number, normalises a valid one to E.164', () async {
      expect((await SendPhoneOtp(auth)('123')).failureOrNull, isA<ValidationFailure>());
      when(() => auth.sendPhoneOtp('+923001234567')).thenAnswer((_) async => const Success(null));
      expect((await SendPhoneOtp(auth)('0300 1234567')).isSuccess, isTrue);
    });

    test('rejects a too-short code', () async {
      final r = await VerifyPhoneOtp(auth)(const VerifyOtpParams(phone: '03001234567', token: '12'));
      expect(r.failureOrNull, isA<ValidationFailure>());
    });

    test('verifies with the normalised number', () async {
      when(() => auth.verifyPhoneOtp(phone: '+923001234567', token: '123456')).thenAnswer((_) async => const Success(null));
      final r = await VerifyPhoneOtp(auth)(const VerifyOtpParams(phone: '03001234567', token: '123456'));
      expect(r.isSuccess, isTrue);
    });
  });

  group('session use cases', () {
    test('WatchSession exposes the repository stream', () async {
      final p = profile();
      when(() => session.watchSession()).thenAnswer((_) => Stream.value(p));
      expect(await WatchSession(session)(const NoParams()).first, p);
    });

    test('SignOut and RefreshProfile delegate', () async {
      when(() => session.signOut()).thenAnswer((_) async => const Success(null));
      when(() => session.refreshProfile()).thenAnswer((_) async => const Success(null));
      expect((await SignOut(session)(const NoParams())).isSuccess, isTrue);
      expect((await RefreshProfile(session)(const NoParams())).isSuccess, isTrue);
      verify(() => session.signOut()).called(1);
      verify(() => session.refreshProfile()).called(1);
    });
  });
}
