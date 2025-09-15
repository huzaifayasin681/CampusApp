// lib/controllers/analytics_controller.dart
import 'package:flutter/material.dart';
import '../../services/analytics_service.dart';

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

  // Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}