import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/validators.dart';
import '../entities/app_profile.dart';
import '../entities/sign_up_data.dart';
import '../entities/user_role.dart';
import '../repositories/auth_repositories.dart';

final class SignInParams {
  const SignInParams({required this.email, required this.password});
  final String email;
  final String password;
}

final class SignInWithEmail implements UseCase<void, SignInParams> {
  const SignInWithEmail(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(SignInParams p) async {
    if (!Validators.isEmail(p.email)) return const Err(ValidationFailure('Enter a valid email address.'));
    if (p.password.isEmpty) return const Err(ValidationFailure('Enter your password.'));
    return _repository.signInWithEmail(email: p.email.trim(), password: p.password);
  }
}

final class SignUpUser implements UseCase<bool, SignUpData> {
  const SignUpUser(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<bool>> call(SignUpData d) async {
    if (d.fullName.trim().isEmpty) return const Err(ValidationFailure('Enter your name.'));
    if (!Validators.isEmail(d.email)) return const Err(ValidationFailure('Enter a valid email address.'));
    if (!Validators.isStrongEnough(d.password)) return const Err(ValidationFailure('Password must be at least 8 characters.'));
    if (d.phone != null && d.phone!.trim().isNotEmpty && !Validators.isPhone(d.phone)) {
      return const Err(ValidationFailure('Enter a valid phone number.'));
    }
    if (!UserRole.selfRegistrable.contains(d.role)) return const Err(PermissionFailure('This role cannot be chosen at sign-up.'));
    if (d.role == UserRole.candidate && (d.sectorId == null || d.sectorId!.isEmpty)) {
      return const Err(ValidationFailure('Choose the sector you will serve.'));
    }
    if (d.role.isProvider && (d.orgName == null || d.orgName!.trim().isEmpty)) {
      return const Err(ValidationFailure('Enter your organization or business name.'));
    }
    return _repository.signUp(d);
  }
}

final class SendPhoneOtp implements UseCase<void, String> {
  const SendPhoneOtp(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String phone) async {
    if (!Validators.isPhone(phone)) return const Err(ValidationFailure('Enter a valid phone number.'));
    return _repository.sendPhoneOtp(Validators.toE164(phone));
  }
}

final class VerifyOtpParams {
  const VerifyOtpParams({required this.phone, required this.token});
  final String phone;
  final String token;
}

final class VerifyPhoneOtp implements UseCase<void, VerifyOtpParams> {
  const VerifyPhoneOtp(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(VerifyOtpParams p) async {
    if (p.token.trim().length < 4) return const Err(ValidationFailure('Enter the code you received by SMS.'));
    return _repository.verifyPhoneOtp(phone: Validators.toE164(p.phone), token: p.token.trim());
  }
}

final class WatchSession implements StreamUseCase<AppProfile?, NoParams> {
  const WatchSession(this._repository);
  final SessionRepository _repository;

  @override
  Stream<AppProfile?> call(NoParams params) => _repository.watchSession();
}

final class RefreshProfile implements UseCase<void, NoParams> {
  const RefreshProfile(this._repository);
  final SessionRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.refreshProfile();
}

final class SignOut implements UseCase<void, NoParams> {
  const SignOut(this._repository);
  final SessionRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.signOut();
}
