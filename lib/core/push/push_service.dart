/// Source of the device's push token. The app depends on this interface only.
///
/// [NoopPushService] is bound today. To enable Firebase Cloud Messaging implement this with `firebase_messaging`
/// (`getToken`, `onTokenRefresh`), bind it in `composition_root.dart` and follow the push section of
/// DEVELOPER_GUIDE.md. Nothing else in the app changes.
abstract interface class PushService {
  /// Asks for permission if needed and returns the token, or null when push is unavailable or refused.
  Future<String?> requestToken();

  /// Emits a new token when the platform rotates it.
  Stream<String> get onTokenRefresh;

  String get platform;
}

final class NoopPushService implements PushService {
  const NoopPushService();
  @override
  Future<String?> requestToken() async => null;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  String get platform => 'android';
}
