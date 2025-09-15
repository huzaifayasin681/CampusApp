// lib/controllers/event_controller.dart
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/registration.dart';
import '../models/attendance.dart';
import '../services/event_service.dart';
import '../services/offline_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class EventController extends ChangeNotifier {
  final EventService _eventService = EventService();
  final OfflineService _offlineService = OfflineService();
  
  List<Event> _events = [];
  Event? _selectedEvent;
  List<Registration> _registrations = [];
  List<Attendance> _attendances = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isOffline = false;

  List<Event> get events => _events;
  Event? get selectedEvent => _selectedEvent;
  List<Registration> get registrations => _registrations;
  List<Attendance> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;

  EventController() {
    // Initialize connectivity listener
    Connectivity().onConnectivityChanged.listen((result) {
      _handleConnectivityChange(result);
    });
    
    // Check initial connectivity
    Connectivity().checkConnectivity().then((result) {
      _handleConnectivityChange(result);
    });
  }

  void _handleConnectivityChange(ConnectivityResult result) {
    final bool wasOffline = _isOffline;
    _isOffline = result == ConnectivityResult.none;
    
    if (wasOffline && !_isOffline) {
      // Device came back online, sync data
      _syncDataAfterOffline();
    }
    
    notifyListeners();
  }

  Future<void> _syncDataAfterOffline() async {
    // Implement sync logic here if needed
  }

  // Load events from API or cache
  Future<void> loadEvents() async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      if (_isOffline) {
        // Load from cache
        _events = await _offlineService.getCachedEvents();
      } else {
        // Load from API
        _events = await _eventService.getAllEvents();
        // Cache for offline use
        await _offlineService.cacheEvents(_events);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Select an event
  void selectEvent(Event event) {
    _selectedEvent = event;
    notifyListeners();
  }

  // Create a new event
  Future<bool> createEvent(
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
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final event = await _eventService.createEvent(
        title,
        description,
        location,
        eventDate,
        startTime,
        endTime,
        organizerId,
        maxParticipants: maxParticipants,
        category: category,
        image: image,
      );

      if (event != null) {
        _events.add(event);
      }

      _isLoading = false;
      notifyListeners();
      return event != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update an event
  Future<bool> updateEvent(Event event) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final updatedEvent = await _eventService.updateEvent(event);

      if (updatedEvent != null) {
        final index = _events.indexWhere((e) => e.id == event.id);
        if (index >= 0) {
          _events[index] = updatedEvent;
        }
        if (_selectedEvent?.id == event.id) {
          _selectedEvent = updatedEvent;
        }
      }

      _isLoading = false;
      notifyListeners();
      return updatedEvent != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete an event
  Future<bool> deleteEvent(int eventId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final result = await _eventService.deleteEvent(eventId);

      if (result) {
        _events.removeWhere((e) => e.id == eventId);
        if (_selectedEvent?.id == eventId) {
          _selectedEvent = null;
        }
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Register for an event
  Future<bool> registerForEvent(int eventId, int userId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final registration = await _eventService.registerForEvent(eventId, userId);

      if (registration != null) {
        _registrations.add(registration);
      }

      _isLoading = false;
      notifyListeners();
      return registration != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Load user registrations
  Future<void> loadUserRegistrations(int userId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      if (_isOffline) {
        // Load from cache
        _registrations = await _offlineService.getCachedRegistrations();
      } else {
        // Load from API
        _registrations = await _eventService.getUserRegistrations(userId);
        // Cache for offline use
        await _offlineService.cacheRegistrations(_registrations);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Check in to an event
  Future<bool> checkInToEvent(String qrCode) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final result = await _eventService.checkInToEvent(qrCode);

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Load event attendees
  Future<void> loadEventAttendees(int eventId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _attendances = await _eventService.getEventAttendees(eventId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Filter events by category
  Future<void> filterEventsByCategory(String category) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _events = await _eventService.getEventsByCategory(category);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Filter events by date
  Future<void> filterEventsByDate(String date) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _events = await _eventService.getEventsByDate(date);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Filter events by location
  Future<void> filterEventsByLocation(String location) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _events = await _eventService.getEventsByLocation(location);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Get organizer's events
  Future<void> loadOrganizerEvents(int organizerId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _events = await _eventService.getEventsByOrganizer(organizerId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}