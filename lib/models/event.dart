// lib/models/event.dart
class Event {
  final int? id;
  final String title;
  final String description;
  final String location;
  final String eventDate;
  final String startTime;
  final String endTime;
  final int organizerId;
  final int? maxParticipants;
  final String? category;
  final String? image;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  Event({
    this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.organizerId,
    this.maxParticipants,
    this.category,
    this.image,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  Event copy({
    int? id,
    String? title,
    String? description,
    String? location,
    String? eventDate,
    String? startTime,
    String? endTime,
    int? organizerId,
    int? maxParticipants,
    String? category,
    String? image,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) =>
      Event(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        location: location ?? this.location,
        eventDate: eventDate ?? this.eventDate,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        organizerId: organizerId ?? this.organizerId,
        maxParticipants: maxParticipants ?? this.maxParticipants,
        category: category ?? this.category,
        image: image ?? this.image,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static Event fromMap(Map<String, dynamic> map) => Event(
        id: map['id'],
        title: map['title'],
        description: map['description'],
        location: map['location'],
        eventDate: map['event_date'],
        startTime: map['start_time'],
        endTime: map['end_time'],
        organizerId: map['organizer_id'],
        maxParticipants: map['max_participants'],
        category: map['category'],
        image: map['image'],
        isActive: map['is_active'] == 1,
        createdAt: map['created_at'],
        updatedAt: map['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'location': location,
        'event_date': eventDate,
        'start_time': startTime,
        'end_time': endTime,
        'organizer_id': organizerId,
        'max_participants': maxParticipants,
        'category': category,
        'image': image,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}