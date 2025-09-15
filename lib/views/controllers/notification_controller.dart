// lib/controllers/notification_controller.dart
import 'package:flutter/material.dart';
// import '../models/notification.dart';
import '../../models/notification.dart';
// import '../services/notification_service.dart';
import '../../services/notification_service.dart';

class NotificationController extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Load user notifications
  Future<void> loadUserNotifications(int userId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _notifications = await _notificationService.getUserNotifications(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load unread notifications
  Future<void> loadUnreadNotifications(int userId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      _notifications = await _notificationService.getUnreadNotifications(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(int notificationId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final result = await _notificationService.markNotificationAsRead(notificationId);

      if (result) {
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index >= 0) {
          _notifications[index] = _notifications[index].copy(isRead: true);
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

  // Mark all notifications as read
  Future<bool> markAllAsRead(int userId) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      final result = await _notificationService.markAllNotificationsAsRead(userId);

      if (result) {
        _notifications = _notifications.map((n) => n.copy(isRead: true)).toList();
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

  // Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
} 