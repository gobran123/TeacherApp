enum NotificationType {
  assignment,
  behavior,
  excuse,
  message,
  announcement,
  reminder
}

class NotificationModel {
  final int? id;
  final int userId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      type: NotificationType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'] as String,
        orElse: () => NotificationType.announcement,
      ),
      title: map['title'] as String,
      body: map['body'] as String,
      data: map['data'] as Map<String, dynamic>?,
      isRead: map['is_read'] == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.toString().split('.').last,
      'title': title,
      'body': body,
      'data': data,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}