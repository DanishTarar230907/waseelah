import '../../domain/entities/app_notification.dart';

abstract final class NotificationModel {
  static AppNotification fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        title: (j['title'] as String?) ?? '',
        body: (j['body'] as String?) ?? '',
        data: Map<String, dynamic>.from((j['data'] as Map?) ?? const {}),
        createdAt: DateTime.parse(j['created_at'] as String),
        readAt: j['read_at'] == null ? null : DateTime.parse(j['read_at'] as String),
      );
}
