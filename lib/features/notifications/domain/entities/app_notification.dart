import 'package:equatable/equatable.dart';

/// Route a notification payload points to (shared by the in-app list and push taps), or null.
String? routeForNotificationData(Map<String, dynamic> data) {
  final request = data['request_id'];
  if (request is String && request.isNotEmpty) return '/requests/$request';
  if (data['donation_offer_id'] is String) return '/donations';
  return null;
}

/// One in-app notification (created by the database when something happens).
final class AppNotification extends Equatable {
  const AppNotification({required this.id, required this.title, required this.body, required this.data, required this.createdAt, this.readAt});

  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  /// App route this notification points to (request or donation offer), or null when it has no target.
  String? get route => routeForNotificationData(data);

  @override
  List<Object?> get props => [id, title, body, data, createdAt, readAt];
}
