// lib/services/event_service.dart
import '../models/event.dart';
import '../database/daos/event_dao.dart';
import '../database/daos/registration_dao.dart';
import '../database/daos/attendance_dao.dart';
import '../models/registration.dart';
import '../models/attendance.dart';
import 'qr_service.dart';
import 'notification_service.dart';
import '../database/daos/registration_dao.dart';
import '../database/daos/attendance_dao.dart';

class EventService {
  final EventDao _eventDao = EventDao();
  final RegistrationDao _registrationDao = RegistrationDao();
  final AttendanceDao _attendanceDao = AttendanceDao();
  final QrService _qrService = QrService();
  final NotificationService _notificationService = NotificationService();

  // Create a new event
  Future<Event?> createEvent(
    String title,
    String description,
    String location,
    String eventDate,
    String startTime,
    String endTime,
    int organizerId, {
    int? maxParticipants,
    String? category,
    String? image,
  }) async {
    final now = DateTime.now().toIso8601String();
    
    final event = Event(
      title: title,
      description: description,
      location: location,
      eventDate: eventDate,
      startTime: startTime,
      endTime: endTime,
      organizerId: organizerId,
      maxParticipants: maxParticipants,
      category: category,
      image: image,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
    
    final id = await _eventDao.insertEvent(event);
    return _eventDao.getEventById(id);
  }
  
  // Get all events
  Future<List<Event>> getAllEvents() async {
    return _eventDao.getAllEvents();
  }
  
  // Get event by ID
  Future<Event?> getEventById(int id) async {
    return _eventDao.getEventById(id);
  }
  
  // Update event
  Future<Event?> updateEvent(Event event) async {
    event = event.copy(updatedAt: DateTime.now().toIso8601String());
    await _eventDao.updateEvent(event);
    return _eventDao.getEventById(event.id!);
  }
  
  // Delete event
  Future<bool> deleteEvent(int id) async {
    final result = await _eventDao.deleteEvent(id);
    return result > 0;
  }
  
  // Register for an event
  Future<Registration?> registerForEvent(int eventId, int userId) async {
    // Check if user is already registered
    final existingRegistration = 
        await _registrationDao.getRegistrationByEventAndUser(eventId, userId);
    if (existingRegistration != null) {
      throw Exception('User is already registered for this event');
    }
    
    // Check if event exists
    final event = await _eventDao.getEventById(eventId);
    if (event == null) {
      throw Exception('Event not found');
    }
    
    // Check if event has reached max participants
    if (event.maxParticipants != null) {
      final registrations = await _registrationDao.getRegistrationsByEventId(eventId);
      if (registrations.length >= event.maxParticipants!) {
        throw Exception('Event has reached maximum participants');
      }
    }
    
    // Generate QR code
    final qrCode = await _qrService.generateQRCode(eventId, userId);
    
    // Create registration
    final now = DateTime.now().toIso8601String();
    final registration = Registration(
      eventId: eventId,
      userId: userId,
      registrationDate: now,
      status: 'pending', // Default status
      qrCode: qrCode,
      createdAt: now,
      updatedAt: now,
    );
    
    final id = await _registrationDao.insertRegistration(registration);
    
    // Send notification
    await _notificationService.sendEventRegistrationNotification(
      userId, 
      eventId, 
      event.title
    );
    
    return _registrationDao.getRegistrationById(id);
  }
  
  // Approve or reject registration
  Future<Registration?> updateRegistrationStatus(
      int registrationId, String status) async {
    final registration = await _registrationDao.getRegistrationById(registrationId);
    if (registration == null) {
      throw Exception('Registration not found');
    }
    
    final updatedRegistration = registration.copy(
      status: status,
      updatedAt: DateTime.now().toIso8601String(),
    );
    
    await _registrationDao.updateRegistration(updatedRegistration);
    
    // Send notification
    final event = await _eventDao.getEventById(registration.eventId);
    if (event != null) {
      await _notificationService.sendRegistrationStatusNotification(
        registration.userId, 
        registration.eventId, 
        event.title, 
        status
      );
    }
    
    return _registrationDao.getRegistrationById(registrationId);
  }
  
  // Get registrations for an event
  Future<List<Registration>> getRegistrationsForEvent(int eventId) async {
    return _registrationDao.getRegistrationsByEventId(eventId);
  }
  
  // Get user registrations
  Future<List<Registration>> getUserRegistrations(int userId) async {
    return _registrationDao.getRegistrationsByUserId(userId);
  }
  
  // Check in to an event
  Future<bool> checkInToEvent(String qrCode) async {
    // Validate QR code
    final registrationInfo = await _qrService.decodeQRCode(qrCode);
    if (registrationInfo == null) {
      throw Exception('Invalid QR code');
    }
    
    final eventId = registrationInfo['eventId'];
    final userId = registrationInfo['userId'];
    
    // Check if registration exists and is approved
    final registration = 
        await _registrationDao.getRegistrationByEventAndUser(eventId, userId);
    if (registration == null) {
      throw Exception('No registration found');
    }
    
    if (registration.status != 'approved') {
      throw Exception('Registration is not approved');
    }
    
    // Check if user has already checked in
    final existingAttendance = 
        await _attendanceDao.getAttendanceByEventAndUser(eventId, userId);
    if (existingAttendance != null) {
      throw Exception('User has already checked in');
    }
    
    // Create attendance record
    final now = DateTime.now().toIso8601String();
    final attendance = Attendance(
      eventId: eventId,
      userId: userId,
      checkInTime: now,
      createdAt: now,
      updatedAt: now,
    );
    
    final id = await _attendanceDao.insertAttendance(attendance);
    
    // Send notification
    final event = await _eventDao.getEventById(eventId);
    if (event != null) {
      await _notificationService.sendCheckInConfirmationNotification(
        userId, 
        eventId, 
        event.title
      );
    }
    
    return id > 0;
  }
  
  // Get event attendees
  Future<List<Attendance>> getEventAttendees(int eventId) async {
    return _attendanceDao.getAttendancesByEventId(eventId);
  }
  
  // Count attendees for an event
  Future<int> countEventAttendees(int eventId) async {
    return _attendanceDao.countAttendeesByEvent(eventId);
  }
  
  // Filter events by category
  Future<List<Event>> getEventsByCategory(String category) async {
    return _eventDao.getEventsByCategory(category);
  }
  
  // Filter events by date
  Future<List<Event>> getEventsByDate(String date) async {
    return _eventDao.getEventsByDate(date);
  }
  
  // Filter events by location
  Future<List<Event>> getEventsByLocation(String location) async {
    return _eventDao.getEventsByLocation(location);
  }
  
  // Get events organized by a specific user
  Future<List<Event>> getEventsByOrganizer(int organizerId) async {
    return _eventDao.getEventsByOrganizer(organizerId);
  }
}