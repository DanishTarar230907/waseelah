import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/live_query.dart';
import '../../domain/entities/app_notification.dart';
import '../models/notification_model.dart';

abstract interface class NotificationRemoteDataSource {
  Stream<List<AppNotification>> watchMine();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<void> registerToken(String token, String platform);
  Future<void> unregisterToken(String token);
}

final class SupabaseNotificationRemoteDataSource implements NotificationRemoteDataSource {
  SupabaseNotificationRemoteDataSource(this._client);
  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Stream<List<AppNotification>> watchMine() => liveQuery(
        _client,
        sources: [LiveSource('notifications', column: 'user_id', value: _uid)],
        fetch: () async {
          final rows = await _client.from('notifications').select().eq('user_id', _uid).order('created_at', ascending: false).limit(100) as List;
          return rows.cast<Map<String, dynamic>>().map(NotificationModel.fromJson).toList();
        },
      );

  @override
  Future<void> markRead(String id) async {
    await _client.from('notifications').update({'read_at': DateTime.now().toUtc().toIso8601String()}).eq('id', id);
  }

  @override
  Future<void> markAllRead() async {
    await _client.from('notifications').update({'read_at': DateTime.now().toUtc().toIso8601String()}).eq('user_id', _uid).isFilter('read_at', null);
  }

  @override
  Future<void> registerToken(String token, String platform) async {
    await _client.rpc('register_device_token', params: {'p_token': token, 'p_platform': platform});
  }

  @override
  Future<void> unregisterToken(String token) async {
    await _client.from('device_tokens').delete().eq('token', token);
  }
}
