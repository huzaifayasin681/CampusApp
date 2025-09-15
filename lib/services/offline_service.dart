// lib/services/offline_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event.dart';
import '../models/registration.dart';

class OfflineService {
  // Cache key for events
  static const String _cachedEventsKey = 'cached_events';
  
  // Cache key for user registrations
  static const String _cachedRegistrationsKey = 'cached_registrations';
  
  // Cache events for offline access
  Future<void> cacheEvents(List<Event> events) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Convert events to JSON
    final List<String> eventsJson = 
        events.map((event) => json.encode(event.toMap())).toList();
    
    // Save to SharedPreferences
    await prefs.setStringList(_cachedEventsKey, eventsJson);
  }
  
  // Get cached events
  Future<List<Event>> getCachedEvents() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Get stored events
    final List<String>? eventsJson = prefs.getStringList(_cachedEventsKey);
    
    if (eventsJson == null) {
      return [];
    }
    
    // Convert JSON to events
    return eventsJson
        .map((eventJson) => Event.fromMap(json.decode(eventJson)))
        .toList();
  }
  
  // Cache user registrations for offline access
  Future<void> cacheRegistrations(List<Registration> registrations) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Convert registrations to JSON
    final List<String> registrationsJson = 
        registrations.map((registration) => json.encode(registration.toMap())).toList();
    
    // Save to SharedPreferences
    await prefs.setStringList(_cachedRegistrationsKey, registrationsJson);
  }
  
  // Get cached registrations
  Future<List<Registration>> getCachedRegistrations() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // Get stored registrations
    final List<String>? registrationsJson = prefs.getStringList(_cachedRegistrationsKey);
    
    if (registrationsJson == null) {
      return [];
    }
    
    // Convert JSON to registrations
    return registrationsJson
        .map((registrationJson) => Registration.fromMap(json.decode(registrationJson)))
        .toList();
  }
  
  // Clear cached data
  Future<void> clearCache() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedEventsKey);
    await prefs.remove(_cachedRegistrationsKey);
  }
}