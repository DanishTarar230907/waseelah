import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_profile.dart';
import '../../domain/entities/sign_up_data.dart';
import '../../domain/usecases/auth_usecases.dart';

/// Live profile of the signed-in user (null = signed out). The router and every dashboard read this.
final sessionProvider = StreamProvider<AppProfile?>((ref) => ref.watch(watchSessionProvider)(const NoParams()));

/// Runs auth actions and exposes busy / error state; widgets never call repositories.
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<T>> _run<T>(Future<Result<T>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }

  Future<Result<void>> signIn(String email, String password) =>
      _run(() => ref.read(signInWithEmailProvider)(SignInParams(email: email, password: password)));

  /// Success value: `true` if signed in immediately, `false` if email confirmation is required.
  Future<Result<bool>> signUp(SignUpData data) => _run(() => ref.read(signUpUserProvider)(data));

  Future<Result<void>> sendOtp(String phone) => _run(() => ref.read(sendPhoneOtpProvider)(phone));

  Future<Result<void>> verifyOtp(String phone, String token) =>
      _run(() => ref.read(verifyPhoneOtpProvider)(VerifyOtpParams(phone: phone, token: token)));

  Future<Result<void>> refreshProfile() => _run(() => ref.read(refreshProfileProvider)(const NoParams()));

  Future<Result<void>> signOut() => _run(() => ref.read(signOutProvider)(const NoParams()));

  Failure? get lastFailure => state.error is Failure ? state.error as Failure : null;
}
