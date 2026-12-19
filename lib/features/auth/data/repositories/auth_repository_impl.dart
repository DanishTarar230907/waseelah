import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_profile.dart';
import '../../domain/entities/sign_up_data.dart';
import '../../domain/repositories/auth_repositories.dart';
import '../datasources/auth_remote_data_source.dart';

/// Supabase-backed implementation of both focused auth interfaces.
final class AuthRepositoryImpl implements AuthRepository, SessionRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Stream<AppProfile?> watchSession() => _remote.watchProfile().map((m) => m?.toEntity());

  @override
  Future<Result<void>> refreshProfile() => guardCall(_remote.refreshProfile);

  @override
  Future<Result<void>> signInWithEmail({required String email, required String password}) =>
      guardCall(() => _remote.signInWithEmail(email, password));

  @override
  Future<Result<bool>> signUp(SignUpData data) => guardCall(() => _remote.signUp(data));

  @override
  Future<Result<void>> sendPhoneOtp(String phone) => guardCall(() => _remote.sendPhoneOtp(phone));

  @override
  Future<Result<void>> verifyPhoneOtp({required String phone, required String token}) =>
      guardCall(() => _remote.verifyPhoneOtp(phone, token));

  @override
  Future<Result<void>> signOut() => guardCall(_remote.signOut);
}
