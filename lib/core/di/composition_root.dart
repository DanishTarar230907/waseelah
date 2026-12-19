import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repositories.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/sectors/data/datasources/sector_data_sources.dart';
import '../../features/sectors/data/repositories/sector_repository_impl.dart';
import '../../features/sectors/domain/repositories/sector_repository.dart';
import '../../features/sectors/domain/usecases/get_sectors.dart';

/// COMPOSITION ROOT: the only file that binds interfaces to concrete (Supabase / SharedPreferences) classes.
/// Presentation and domain code depend on abstractions; tests override these providers with fakes.

// ---- infrastructure -------------------------------------------------------------------------------------------------
final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

/// Overridden in `main()` once SharedPreferences has been loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw StateError('sharedPreferencesProvider must be overridden'));

// ---- auth -----------------------------------------------------------------------------------------------------------
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) => SupabaseAuthRemoteDataSource(ref.watch(supabaseClientProvider)));

final _authRepositoryImplProvider = Provider<AuthRepositoryImpl>((ref) => AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider)));
final authRepositoryProvider = Provider<AuthRepository>((ref) => ref.watch(_authRepositoryImplProvider));
final sessionRepositoryProvider = Provider<SessionRepository>((ref) => ref.watch(_authRepositoryImplProvider));

final signInWithEmailProvider = Provider((ref) => SignInWithEmail(ref.watch(authRepositoryProvider)));
final signUpUserProvider = Provider((ref) => SignUpUser(ref.watch(authRepositoryProvider)));
final sendPhoneOtpProvider = Provider((ref) => SendPhoneOtp(ref.watch(authRepositoryProvider)));
final verifyPhoneOtpProvider = Provider((ref) => VerifyPhoneOtp(ref.watch(authRepositoryProvider)));
final watchSessionProvider = Provider((ref) => WatchSession(ref.watch(sessionRepositoryProvider)));
final refreshProfileProvider = Provider((ref) => RefreshProfile(ref.watch(sessionRepositoryProvider)));
final signOutProvider = Provider((ref) => SignOut(ref.watch(sessionRepositoryProvider)));

// ---- sectors --------------------------------------------------------------------------------------------------------
final sectorRepositoryProvider = Provider<SectorRepository>((ref) => SectorRepositoryImpl(
      SupabaseSectorRemoteDataSource(ref.watch(supabaseClientProvider)),
      PrefsSectorLocalDataSource(ref.watch(sharedPreferencesProvider)),
    ));
final getSectorsProvider = Provider((ref) => GetSectors(ref.watch(sectorRepositoryProvider)));
