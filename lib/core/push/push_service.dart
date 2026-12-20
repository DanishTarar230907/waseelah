/// Source of the device's push token. The app depends on this interface only.
///
/// `FirebasePushService` is bound by `main.dart` when Firebase is configured (google-services.json present on Android);
/// otherwise [NoopPushService] keeps push off. See the push section of DEVELOPER_GUIDE.md.
abstract interface class PushService {
  /// Asks for permission if needed and returns the token, or null when push is unavailable or refused.
  Future<String?> requestToken();

  /// Emits a new token when the platform rotates it.
  Stream<String> get onTokenRefresh;

  /// App route to open when the user taps a push notification (cold start or background), e.g. `/requests/<id>`.
  Stream<String> get onTapRoute;

  /// Route of the notification that launched the app from a terminated state, if any.
  Future<String?> initialRoute();

  String get platform;
}

final class NoopPushService implements PushService {
  const NoopPushService();
  @override
  Future<String?> requestToken() async => null;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<String> get onTapRoute => const Stream.empty();
  @override
  Future<String?> initialRoute() async => null;
  @override
  String get platform => 'android';
}
