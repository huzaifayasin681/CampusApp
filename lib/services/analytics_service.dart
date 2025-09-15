// lib/services/analytics_service.dart
import '../database/daos/event_dao.dart';
import '../database/daos/registration_dao.dart';
import '../database/daos/attendance_dao.dart';
import '../database/daos/feedback_dao.dart';
import '../models/event.dart';

class AnalyticsService {
  final EventDao _eventDao = EventDao();
  final RegistrationDao _registrationDao = RegistrationDao();
  final AttendanceDao _attendanceDao = AttendanceDao();
  final FeedbackDao _feedbackDao = FeedbackDao();
  
  // Get event registration count
  Future<int> getEventRegistrationCount(int eventId) async {
    final registrations = await _registrationDao.getRegistrationsByEventId(eventId);
    return registrations.length;
  }
  
  // Get event attendance count
  Future<int> getEventAttendanceCount(int eventId) async {
    return _attendanceDao.countAttendeesByEvent(eventId);
  }
  
  // Calculate attendance rate
  Future<double> getEventAttendanceRate(int eventId) async {
    final registrationCount = await getEventRegistrationCount(eventId);
    if (registrationCount == 0) {
      return 0.0;
    }
    
    final attendanceCount = await getEventAttendanceCount(eventId);
    return attendanceCount / registrationCount;
  }
  
  // Get event average rating
  Future<double> getEventAverageRating(int eventId) async {
    return _feedbackDao.getAverageRatingForEvent(eventId);
  }
  
  // Get event feedback count
  Future<int> getEventFeedbackCount(int eventId) async {
    final feedbacks = await _feedbackDao.getFeedbacksByEventId(eventId);
    return feedbacks.length;
  }
  
  // Submit event feedback
  Future<bool> submitEventFeedback(int eventId, int userId, double rating, String? comment) async {
    final now = DateTime.now().toIso8601String();
    
    final feedback = EventFeedback(
      eventId: eventId,
      userId: userId,
      rating: rating,
      comment: comment,
      createdAt: now,
      updatedAt: now,
    );
    
    final id = await _feedbackDao.insertFeedback(feedback);
    return id > 0;
  }
  
  // Get all event statistics
  Future<Map<String, dynamic>> getEventStatistics(int eventId) async {
    final event = await _eventDao.getEventById(eventId);
    if (event == null) {
      throw Exception('Event not found');
    }
    
    final registrationCount = await getEventRegistrationCount(eventId);
    final attendanceCount = await getEventAttendanceCount(eventId);
    final attendanceRate = await getEventAttendanceRate(eventId);
    final averageRating = await getEventAverageRating(eventId);
    final feedbackCount = await getEventFeedbackCount(eventId);
    
    return {
      'event': event,
      'registrationCount': registrationCount,
      'attendanceCount': attendanceCount,
      'attendanceRate': attendanceRate,
      'averageRating': averageRating,
      'feedbackCount': feedbackCount,
    };
  }
  
  // Get statistics for all events of an organizer
  Future<List<Map<String, dynamic>>> getOrganizerEventStatistics(int organizerId) async {
    final events = await _eventDao.getEventsByOrganizer(organizerId);
    
    final result = <Map<String, dynamic>>[];
    for (var event in events) {
      final stats = await getEventStatistics(event.id!);
      result.add(stats);
    }
    
    return result;
  }
}

// EventFeedback model needed for this service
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