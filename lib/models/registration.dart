// lib/models/registration.dart
class Registration {
  final int? id;
  final int eventId;
  final int userId;
  final String registrationDate;
  final String status; // 'pending', 'approved', 'rejected'
  final String qrCode;
  final String createdAt;
  final String updatedAt;

  Registration({
    this.id,
    required this.eventId,
    required this.userId,
    required this.registrationDate,
    required this.status,
    required this.qrCode,
    required this.createdAt,
    required this.updatedAt,
  });

  Registration copy({
    int? id,
    int? eventId,
    int? userId,
    String? registrationDate,
    String? status,
    String? qrCode,
    String? createdAt,
    String? updatedAt,
  }) =>
      Registration(
        id: id ?? this.id,
        eventId: eventId ?? this.eventId,
        userId: userId ?? this.userId,
        registrationDate: registrationDate ?? this.registrationDate,
        status: status ?? this.status,
        qrCode: qrCode ?? this.qrCode,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static Registration fromMap(Map<String, dynamic> map) => Registration(
        id: map['id'],
        eventId: map['event_id'],
        userId: map['user_id'],
        registrationDate: map['registration_date'],
        status: map['status'],
        qrCode: map['qr_code'],
        createdAt: map['created_at'],
        updatedAt: map['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'event_id': eventId,
        'user_id': userId,
        'registration_date': registrationDate,
        'status': status,
        'qr_code': qrCode,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}