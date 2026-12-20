import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification.dart';
import '../repositories/notification_repository.dart';

final class WatchNotifications implements StreamUseCase<List<AppNotification>, NoParams> {
  const WatchNotifications(this._repository);
  final NotificationRepository _repository;
  @override
  Stream<List<AppNotification>> call(NoParams params) => _repository.watchMine();
}

final class MarkNotificationRead implements UseCase<void, String> {
  const MarkNotificationRead(this._repository);
  final NotificationRepository _repository;
  @override
  Future<Result<void>> call(String id) => _repository.markRead(id);
}

final class MarkAllNotificationsRead implements UseCase<void, NoParams> {
  const MarkAllNotificationsRead(this._repository);
  final NotificationRepository _repository;
  @override
  Future<Result<void>> call(NoParams params) => _repository.markAllRead();
}

final class RegisterDeviceToken implements UseCase<void, ({String token, String platform})> {
  const RegisterDeviceToken(this._repository);
  final DeviceTokenRepository _repository;
  @override
  Future<Result<void>> call(({String token, String platform}) p) => _repository.register(p.token, p.platform);
}

final class UnregisterDeviceToken implements UseCase<void, String> {
  const UnregisterDeviceToken(this._repository);
  final DeviceTokenRepository _repository;
  @override
  Future<Result<void>> call(String token) => _repository.unregister(token);
}
