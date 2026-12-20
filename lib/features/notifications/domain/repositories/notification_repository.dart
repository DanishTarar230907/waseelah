import '../../../../core/result/result.dart';
import '../entities/app_notification.dart';

abstract interface class NotificationRepository {
  /// The signed-in user's notifications, newest first, live.
  Stream<List<AppNotification>> watchMine();

  Future<Result<void>> markRead(String id);
  Future<Result<void>> markAllRead();
}

abstract interface class DeviceTokenRepository {
  Future<Result<void>> register(String token, String platform);
  Future<Result<void>> unregister(String token);
}
