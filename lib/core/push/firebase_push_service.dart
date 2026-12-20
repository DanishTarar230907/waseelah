import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/notifications/domain/entities/app_notification.dart';
import 'push_service.dart';

/// Firebase Cloud Messaging implementation. Only constructed after `Firebase.initializeApp()` succeeded.
final class FirebasePushService implements PushService {
  FirebasePushService([FirebaseMessaging? messaging]) : _messaging = messaging ?? FirebaseMessaging.instance;
  final FirebaseMessaging _messaging;

  @override
  Future<String?> requestToken() async {
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return null;
      // v17's replacement (register/onRegistered) yields an Installation ID, a different send target; the
      // push-notification Edge Function sends to classic FCM registration tokens (HTTP v1 `token`).
      return await _messaging.getToken(); // ignore: deprecated_member_use
    } catch (e) {
      debugPrint('Push token unavailable: $e');
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use -- see requestToken()
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<String> get onTapRoute => FirebaseMessaging.onMessageOpenedApp.map((m) => routeForNotificationData(m.data)).where((r) => r != null).cast<String>();

  @override
  Future<String?> initialRoute() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : routeForNotificationData(message.data);
  }

  @override
  String get platform => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
}
