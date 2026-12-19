import '../../../../core/result/result.dart';
import '../entities/app_profile.dart';
import '../entities/sign_up_data.dart';

/// Proving who you are.
abstract interface class AuthRepository {
  Future<Result<void>> signInWithEmail({required String email, required String password});

  /// Returns `true` when a session was started immediately, `false` when the email must be confirmed first.
  Future<Result<bool>> signUp(SignUpData data);

  Future<Result<void>> sendPhoneOtp(String phone);
  Future<Result<void>> verifyPhoneOtp({required String phone, required String token});
}

/// The current session and its profile.
abstract interface class SessionRepository {
  /// Emits the profile of the signed-in user, or null when signed out.
  Stream<AppProfile?> watchSession();
  Future<Result<void>> refreshProfile();
  Future<Result<void>> signOut();
}
