import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/sign_up_data.dart';
import '../models/profile_model.dart';

/// Talks to Supabase Auth and the `profiles` table. Throws on failure; the repository converts to Failures.
abstract interface class AuthRemoteDataSource {
  Stream<ProfileModel?> watchProfile();
  Future<void> refreshProfile();
  Future<void> signInWithEmail(String email, String password);
  Future<bool> signUp(SignUpData data);
  Future<void> sendPhoneOtp(String phone);
  Future<void> verifyPhoneOtp(String phone, String token);
  Future<void> signOut();
}

final class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  SupabaseAuthRemoteDataSource(this._client);
  final SupabaseClient _client;
  Future<void> Function()? _emitCurrent;

  @override
  Stream<ProfileModel?> watchProfile() {
    late final StreamController<ProfileModel?> controller;
    StreamSubscription<AuthState>? subscription;

    Future<void> emit(String? userId) async {
      try {
        controller.add(userId == null ? null : await _fetchProfile(userId));
      } catch (e, s) {
        controller.addError(e, s);
      }
    }

    controller = StreamController<ProfileModel?>(
      onListen: () {
        _emitCurrent = () => emit(_client.auth.currentUser?.id);
        subscription = _client.auth.onAuthStateChange.listen((state) => emit(state.session?.user.id));
        // Cover the case where the session was restored before we started listening.
        emit(_client.auth.currentUser?.id);
      },
      onCancel: () async {
        _emitCurrent = null;
        await subscription?.cancel();
      },
    );
    return controller.stream;
  }

  Future<ProfileModel?> _fetchProfile(String userId) async {
    final row = await _client.from('profiles').select().eq('id', userId).maybeSingle();
    return row == null ? null : ProfileModel.fromJson(row);
  }

  @override
  Future<void> refreshProfile() async => _emitCurrent?.call();

  @override
  Future<void> signInWithEmail(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<bool> signUp(SignUpData d) async {
    final response = await _client.auth.signUp(
      email: d.email.trim(),
      password: d.password,
      data: {
        'full_name': d.fullName.trim(),
        'role': d.role.dbValue,
        if (d.phone != null && d.phone!.trim().isNotEmpty) 'phone': d.phone!.trim(),
        if (d.sectorId != null) 'sector_id': d.sectorId,
        if (d.orgName != null && d.orgName!.trim().isNotEmpty) 'org_name': d.orgName!.trim(),
        if (d.providerType != null) 'provider_type': d.providerType!.dbValue,
      },
    );
    return response.session != null;
  }

  @override
  Future<void> sendPhoneOtp(String phone) => _client.auth.signInWithOtp(phone: phone);

  @override
  Future<void> verifyPhoneOtp(String phone, String token) => _client.auth.verifyOTP(phone: phone, token: token, type: OtpType.sms);

  @override
  Future<void> signOut() => _client.auth.signOut();
}
