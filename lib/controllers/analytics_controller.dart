// lib/controllers/analytics_controller.dart
import 'package:flutter/material.dart';
import '../services/analytics_service.dart';

class AnalyticsController extends ChangeNotifier {
  final AnalyticsService _analyticsService = AnalyticsService();
  
  Map<String, dynamic>? _eventStatistics;
  List<Map<String, dynamic>> _organizerStatistics = [];
  bool _isLoading = false;
  String _errorMessage = '';

  Map<String, dynamic>? get eventStatistics => _eventStatistics;
  List<Map<String, dynamic>> get organizerStatistics => _organizerStatistics;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Load event statistics
  Future<void> loadEventStatistics(int eventId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _eventStatistics = await _analyticsService.getEventStatistics(eventId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load organizer's events statistics
  Future<void> loadOrganizerStatistics(int organizerId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _organizerStatistics = await _analyticsService.getOrganizerEventStatistics(organizerId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Get registration count for an event
  Future<int> getEventRegistrationCount(int eventId) async {
    try {
      return await _analyticsService.getEventRegistrationCount(eventId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return 0;
    }
  }

  // Get attendance count for an event
  Future<int> getEventAttendanceCount(int eventId) async {
    try {
      return await _analyticsService.getEventAttendanceCount(eventId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return 0;
    }
  }

  // Get attendance rate for an event
  Future<double> getEventAttendanceRate(int eventId) async {
    try {
      return await _analyticsService.getEventAttendanceRate(eventId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return 0.0;
    }
  }

  // Get average rating for an event
  Future<double> getEventAverageRating(int eventId) async {
    try {
      return await _analyticsService.getEventAverageRating(eventId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return 0.0;
    }
  }

  // Submit feedback for an event
  Future<bool> submitEventFeedback(int eventId, int userId, double rating, String? comment) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final result = await _analyticsService.submitEventFeedback(eventId, userId, rating, comment);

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

  // Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}