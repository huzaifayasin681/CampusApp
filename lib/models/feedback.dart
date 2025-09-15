// lib/models/feedback.dart
class EventFeedback {
  final int? id;
  final int eventId;
  final int userId;
  final double rating;
  final String? comment;
  final String createdAt;
  final String updatedAt;

  EventFeedback({
    this.id,
    required this.eventId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  EventFeedback copy({
    int? id,
    int? eventId,
    int? userId,
    double? rating,
    String? comment,
    String? createdAt,
    String? updatedAt,
  }) =>
      EventFeedback(
        id: id ?? this.id,
        eventId: eventId ?? this.eventId,
        userId: userId ?? this.userId,
        rating: rating ?? this.rating,
        comment: comment ?? this.comment,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static EventFeedback fromMap(Map<String, dynamic> map) => EventFeedback(
        id: map['id'],
        eventId: map['event_id'],
        userId: map['user_id'],
        rating: map['rating'],
        comment: map['comment'],
        createdAt: map['created_at'],
        updatedAt: map['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'event_id': eventId,
        'user_id': userId,
        'rating': rating,
        'comment': comment,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}