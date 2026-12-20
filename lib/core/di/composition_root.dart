import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/admin/data/admin_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/admin/domain/usecases/admin_usecases.dart';
import '../../features/donations/data/datasources/donation_remote_data_source.dart';
import '../../features/donations/data/repositories/donation_repository_impl.dart';
import '../../features/donations/domain/repositories/donation_repository.dart';
import '../../features/donations/domain/usecases/donation_usecases.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/domain/usecases/notification_usecases.dart';
import '../../features/reports/data/report_repository_impl.dart';
import '../../features/reports/domain/repositories/report_repository.dart';
import '../../features/reports/domain/usecases/submit_report.dart';
import '../push/push_service.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repositories.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/candidates/data/datasources/candidate_remote_data_source.dart';
import '../../features/candidates/data/repositories/candidate_repository_impl.dart';
import '../../features/candidates/domain/repositories/candidate_repository.dart';
import '../../features/candidates/domain/usecases/candidate_usecases.dart';
import '../../features/offers/data/datasources/offer_remote_data_source.dart';
import '../../features/offers/data/repositories/offer_repository_impl.dart';
import '../../features/offers/domain/repositories/offer_repository.dart';
import '../../features/offers/domain/usecases/offer_usecases.dart';
import '../../features/surplus_listings/data/datasources/surplus_remote_data_source.dart';
import '../../features/surplus_listings/data/repositories/surplus_repository_impl.dart';
import '../../features/surplus_listings/domain/repositories/surplus_repository.dart';
import '../../features/surplus_listings/domain/usecases/surplus_usecases.dart';
import '../../features/map_location/data/geolocator_location_service.dart';
import '../../features/map_location/domain/repositories/location_service.dart';
import '../../features/map_location/domain/usecases/map_usecases.dart';
import '../../features/map_location/presentation/flutter_map_service.dart';
import '../../features/map_location/presentation/map_service.dart';
import '../../features/profile/data/datasources/profile_remote_data_sources.dart';
import '../../features/profile/data/repositories/profile_repository_impls.dart';
import '../../features/profile/domain/repositories/profile_repositories.dart';
import '../../features/profile/domain/usecases/profile_usecases.dart';
import '../../features/requests/data/datasources/request_remote_data_source.dart';
import '../../features/requests/data/repositories/request_repository_impl.dart';
import '../../features/requests/domain/repositories/request_repository.dart';
import '../../features/requests/domain/usecases/get_nearby_requests.dart';
import '../../features/requests/domain/usecases/request_usecases.dart';
import '../storage/photo_storage.dart';
import '../storage/supabase_photo_storage.dart';
import '../../features/sectors/data/datasources/sector_data_sources.dart';
import '../../features/sectors/data/repositories/sector_repository_impl.dart';
import '../../features/sectors/domain/repositories/sector_repository.dart';
import '../../features/sectors/domain/usecases/get_sectors.dart';
import '../../features/sectors/domain/usecases/suggest_sector.dart';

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
final suggestSectorProvider = Provider((ref) => SuggestSector(ref.watch(sectorRepositoryProvider)));

// ---- location + map -------------------------------------------------------------------------------------------------
final locationServiceProvider = Provider<LocationService>((ref) => const GeolocatorLocationService());
final getCurrentLocationProvider = Provider((ref) => GetCurrentLocation(ref.watch(locationServiceProvider)));

/// Swap the map library here (e.g. a Google Maps implementation) without touching any page.
final mapServiceProvider = Provider<MapService>((ref) => const FlutterMapService());

// ---- candidates / requests / providers / profile --------------------------------------------------------------------
final candidateRepositoryProvider = Provider<CandidateRepository>((ref) => CandidateRepositoryImpl(SupabaseCandidateRemoteDataSource(ref.watch(supabaseClientProvider))));
final getNearbyCandidatesProvider = Provider((ref) => GetNearbyCandidates(ref.watch(candidateRepositoryProvider)));
final setCandidateLocationProvider = Provider((ref) => SetCandidateLocation(ref.watch(candidateRepositoryProvider)));

final requestRepositoryProvider = Provider<RequestRepository>((ref) => RequestRepositoryImpl(SupabaseRequestRemoteDataSource(ref.watch(supabaseClientProvider))));
final getNearbyRequestsProvider = Provider((ref) => GetNearbyRequests(ref.watch(requestRepositoryProvider)));
final watchRequestFeedProvider = Provider((ref) => WatchRequestFeed(ref.watch(requestRepositoryProvider)));
final watchRequestProvider = Provider((ref) => WatchRequest(ref.watch(requestRepositoryProvider)));
final watchRequestEventsProvider = Provider((ref) => WatchRequestEvents(ref.watch(requestRepositoryProvider)));
final createRequestProvider = Provider((ref) => CreateRequest(ref.watch(requestRepositoryProvider)));
final advanceRequestProvider = Provider((ref) => AdvanceRequest(ref.watch(requestRepositoryProvider)));

// ---- offers + surplus -----------------------------------------------------------------------------------------------
final offerRepositoryProvider = Provider<OfferRepository>((ref) => OfferRepositoryImpl(SupabaseOfferRemoteDataSource(ref.watch(supabaseClientProvider))));
final watchRequestOffersProvider = Provider((ref) => WatchRequestOffers(ref.watch(offerRepositoryProvider)));
final watchMyOffersProvider = Provider((ref) => WatchMyOffers(ref.watch(offerRepositoryProvider)));
final makeOfferProvider = Provider((ref) => MakeOffer(ref.watch(offerRepositoryProvider)));
final acceptOfferProvider = Provider((ref) => AcceptOffer(ref.watch(offerRepositoryProvider)));
final withdrawOfferProvider = Provider((ref) => WithdrawOffer(ref.watch(offerRepositoryProvider)));

final surplusRepositoryProvider = Provider<SurplusRepository>((ref) => SurplusRepositoryImpl(SupabaseSurplusRemoteDataSource(ref.watch(supabaseClientProvider))));
final watchAvailableSurplusProvider = Provider((ref) => WatchAvailableSurplus(ref.watch(surplusRepositoryProvider)));
final watchMyListingsProvider = Provider((ref) => WatchMyListings(ref.watch(surplusRepositoryProvider)));
final createListingProvider = Provider((ref) => CreateListing(ref.watch(surplusRepositoryProvider)));
final deactivateListingProvider = Provider((ref) => DeactivateListing(ref.watch(surplusRepositoryProvider)));

// ---- donations / notifications / reports / admin --------------------------------------------------------------------
final donationRepositoryProvider = Provider<DonationRepository>((ref) => DonationRepositoryImpl(SupabaseDonationRemoteDataSource(ref.watch(supabaseClientProvider))));
final watchMyDonationsProvider = Provider((ref) => WatchMyDonations(ref.watch(donationRepositoryProvider)));
final createDonationOfferProvider = Provider((ref) => CreateDonationOffer(ref.watch(donationRepositoryProvider)));
final respondDonationOfferProvider = Provider((ref) => RespondDonationOffer(ref.watch(donationRepositoryProvider)));

final _notificationRepositoryImplProvider = Provider((ref) => NotificationRepositoryImpl(SupabaseNotificationRemoteDataSource(ref.watch(supabaseClientProvider))));
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => ref.watch(_notificationRepositoryImplProvider));
final deviceTokenRepositoryProvider = Provider<DeviceTokenRepository>((ref) => ref.watch(_notificationRepositoryImplProvider));
final watchNotificationsProvider = Provider((ref) => WatchNotifications(ref.watch(notificationRepositoryProvider)));
final markNotificationReadProvider = Provider((ref) => MarkNotificationRead(ref.watch(notificationRepositoryProvider)));
final markAllNotificationsReadProvider = Provider((ref) => MarkAllNotificationsRead(ref.watch(notificationRepositoryProvider)));
final registerDeviceTokenProvider = Provider((ref) => RegisterDeviceToken(ref.watch(deviceTokenRepositoryProvider)));
final unregisterDeviceTokenProvider = Provider((ref) => UnregisterDeviceToken(ref.watch(deviceTokenRepositoryProvider)));

/// Bind a Firebase implementation here to enable push (see DEVELOPER_GUIDE.md).
final pushServiceProvider = Provider<PushService>((ref) => const NoopPushService());

final reportRepositoryProvider = Provider<ReportRepository>((ref) => SupabaseReportRepository(ref.watch(supabaseClientProvider)));
final submitReportProvider = Provider((ref) => SubmitReport(ref.watch(reportRepositoryProvider)));

final adminRepositoryProvider = Provider<AdminRepository>((ref) => SupabaseAdminRepository(ref.watch(supabaseClientProvider)));
final getAdminStatsProvider = Provider((ref) => GetAdminStats(ref.watch(adminRepositoryProvider)));
final watchAdminUsersProvider = Provider((ref) => WatchAdminUsers(ref.watch(adminRepositoryProvider)));
final watchAdminReportsProvider = Provider((ref) => WatchAdminReports(ref.watch(adminRepositoryProvider)));
final setUserVerificationProvider = Provider((ref) => SetUserVerification(ref.watch(adminRepositoryProvider)));
final setUserBannedProvider = Provider((ref) => SetUserBanned(ref.watch(adminRepositoryProvider)));
final resolveReportProvider = Provider((ref) => ResolveReport(ref.watch(adminRepositoryProvider)));

// ---- photos ---------------------------------------------------------------------------------------------------------
final photoStorageProvider = Provider<PhotoStorage>((ref) => SupabasePhotoStorage(ref.watch(supabaseClientProvider)));
final photoPickerProvider = Provider<PhotoPicker>((ref) => const ImagePickerPhotoPicker());

final providerRepositoryProvider = Provider<ProviderRepository>((ref) => ProviderRepositoryImpl(SupabaseProviderRemoteDataSource(ref.watch(supabaseClientProvider))));
final getNearbyProvidersProvider = Provider((ref) => GetNearbyProviders(ref.watch(providerRepositoryProvider)));
final setProviderLocationProvider = Provider((ref) => SetProviderLocation(ref.watch(providerRepositoryProvider)));

final profileRepositoryProvider = Provider<ProfileRepository>((ref) => ProfileRepositoryImpl(SupabaseProfileRemoteDataSource(ref.watch(supabaseClientProvider))));
final updateMySectorProvider = Provider((ref) => UpdateMySector(ref.watch(profileRepositoryProvider)));
