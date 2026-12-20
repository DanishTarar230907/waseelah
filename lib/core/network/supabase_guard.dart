import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/failures.dart';
import '../result/result.dart';

/// Runs a data-source call and converts every exception into a [Failure].
/// This is the only place that knows about Supabase exception types.
Future<Result<T>> guardCall<T>(Future<T> Function() body) async {
  try {
    return Success(await body());
  } on Failure catch (f) {
    return Err(f);
  } catch (e) {
    return Err(mapException(e));
  }
}

Failure mapException(Object e) {
  if (e is AuthException) return AuthFailure(_friendlyAuth(e.message));
  if (e is PostgrestException) return _fromPostgrest(e);
  if (e is SocketException || e is TimeoutException || e is HttpException) return const NetworkFailure();
  if (e is StorageException) return ServerFailure(e.message);
  final text = e.toString();
  if (text.contains('SocketException') || text.contains('ClientException') || text.contains('Failed host lookup')) {
    return const NetworkFailure();
  }
  return const ServerFailure();
}

/// Database functions raise messages such as "invalid_transition: ..." or "proof_required: ..."; surface them clearly.
Failure _fromPostgrest(PostgrestException e) {
  final m = e.message;
  if (m.startsWith('invalid_transition')) return InvalidTransitionFailure(_after(m));
  if (m.startsWith('proof_required')) return ValidationFailure(_after(m));
  if (m.startsWith('invalid_location') || m.startsWith('invalid_listing') || m.startsWith('food_safety') || m.startsWith('invalid_report')) return ValidationFailure(_after(m));
  if (m.startsWith('rate_limited')) return ValidationFailure(_after(m));
  if (m.startsWith('not_verified')) return const PermissionFailure('Your account is waiting for admin approval.');
  if (m.startsWith('forbidden') || e.code == '42501') return PermissionFailure(m.startsWith('forbidden') ? _after(m) : 'You are not allowed to do this.');
  if (e.code == 'P0002') return const NotFoundFailure();
  return ServerFailure(m.isEmpty ? 'Something went wrong. Please try again.' : m);
}

String _after(String m) {
  final i = m.indexOf(':');
  final text = i == -1 ? m : m.substring(i + 1).trim();
  return text.isEmpty ? 'This action is not allowed right now.' : text[0].toUpperCase() + text.substring(1);
}

String _friendlyAuth(String m) {
  final lower = m.toLowerCase();
  if (lower.contains('invalid login')) return 'Wrong email or password.';
  if (lower.contains('already registered')) return 'This email is already registered. Try signing in.';
  if (lower.contains('email not confirmed')) return 'Please confirm your email first (check your inbox).';
  return m;
}
