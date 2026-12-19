import 'package:equatable/equatable.dart';

/// Domain-level error. Data sources throw exceptions; repositories translate them to [Failure]s
/// so that the domain and presentation layers never see Supabase types.
sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No connection. Please check your internet and try again.']);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'You are not allowed to do this.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The item could not be found.']);
}

/// Raised by the domain state machine when a lifecycle step is not allowed.
final class InvalidTransitionFailure extends Failure {
  const InvalidTransitionFailure(super.message);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong. Please try again.']);
}
