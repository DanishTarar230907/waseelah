import '../../../../core/network/supabase_guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';

final class NotificationRepositoryImpl implements NotificationRepository, DeviceTokenRepository {
  const NotificationRepositoryImpl(this._remote);
  final NotificationRemoteDataSource _remote;

  @override
  Stream<List<AppNotification>> watchMine() => _remote.watchMine().handleError((Object e, StackTrace st) => throw mapException(e));

  @override
  Future<Result<void>> markRead(String id) => guardCall(() => _remote.markRead(id));

  @override
  Future<Result<void>> markAllRead() => guardCall(_remote.markAllRead);

  @override
  Future<Result<void>> register(String token, String platform) => guardCall(() => _remote.registerToken(token, platform));

  @override
  Future<Result<void>> unregister(String token) => guardCall(() => _remote.unregisterToken(token));
}
