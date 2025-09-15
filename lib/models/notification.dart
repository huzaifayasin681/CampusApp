// lib/models/notification.dart
class AppNotification {
  final int? id;
  final int userId;
  final String title;
  final String message;
  final int? eventId;
  final bool isRead;
  final String createdAt;
  final String updatedAt;

  AppNotification({
    this.id,
    required this.userId,
    required this.title,
    required this.message,
    this.eventId,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  AppNotification copy({
    int? id,
    int? userId,
    String? title,
    String? message,
    int? eventId,
    bool? isRead,
    String? createdAt,
    String? updatedAt,
  }) =>
      AppNotification(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        message: message ?? this.message,
        eventId: eventId ?? this.eventId,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static AppNotification fromMap(Map<String, dynamic> map) => AppNotification(
        id: map['id'],
        userId: map['user_id'],
        title: map['title'],
        message: map['message'],
        eventId: map['event_id'],
        isRead: map['is_read'] == 1,
        createdAt: map['created_at'],
        updatedAt: map['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'user_id': userId,
        'title': title,
        'message': message,
        'event_id': eventId,
        'is_read': isRead ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}