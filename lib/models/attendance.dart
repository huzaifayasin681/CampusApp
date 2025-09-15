// lib/models/attendance.dart
class Attendance {
  final int? id;
  final int eventId;
  final int userId;
  final String checkInTime;
  final String createdAt;
  final String updatedAt;

  Attendance({
    this.id,
    required this.eventId,
    required this.userId,
    required this.checkInTime,
    required this.createdAt,
    required this.updatedAt,
  });

  Attendance copy({
    int? id,
    int? eventId,
    int? userId,
    String? checkInTime,
    String? createdAt,
    String? updatedAt,
  }) =>
      Attendance(
        id: id ?? this.id,
        eventId: eventId ?? this.eventId,
        userId: userId ?? this.userId,
        checkInTime: checkInTime ?? this.checkInTime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static Attendance fromMap(Map<String, dynamic> map) => Attendance(
        id: map['id'],
        eventId: map['event_id'],
        userId: map['user_id'],
        checkInTime: map['check_in_time'],
        createdAt: map['created_at'],
        updatedAt: map['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'event_id': eventId,
        'user_id': userId,
        'check_in_time': checkInTime,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}