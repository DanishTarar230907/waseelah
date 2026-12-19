import 'package:mocktail/mocktail.dart';
import 'package:waseelah/features/auth/domain/entities/app_profile.dart';
import 'package:waseelah/features/auth/domain/entities/user_role.dart';
import 'package:waseelah/features/auth/domain/repositories/auth_repositories.dart';
import 'package:waseelah/features/sectors/data/datasources/sector_data_sources.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSessionRepository extends Mock implements SessionRepository {}

class MockSectorRemote extends Mock implements SectorRemoteDataSource {}

class MockSectorLocal extends Mock implements SectorLocalDataSource {}

AppProfile profile({UserRole role = UserRole.donor, VerificationStatus verification = VerificationStatus.approved, bool banned = false}) =>
    AppProfile(id: 'u1', fullName: 'Test User', role: role, verification: verification, isBanned: banned);
