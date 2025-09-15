// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/notification.dart';
import '../database/daos/notification_dao.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = 
      FlutterLocalNotificationsPlugin();
  final NotificationDao _notificationDao = NotificationDao();
  
  // Initialize notification service
  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
    );
  }
  
  // Send local notification
  Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'campus_community_channel',
      'Campus Community',
      channelDescription: 'Channel for Campus Community App notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();
    
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );
    
    await _flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      title,
      body,
      platformChannelSpecifics,
    );
  }
  
  // Store notification in database
  Future<AppNotification?> _storeNotification(
    int userId,
    String title,
    String message, {
    int? eventId,
  }) async {
    final now = DateTime.now().toIso8601String();
    
    final notification = AppNotification(
      userId: userId,
      title: title,
      message: message,
      eventId: eventId,
      isRead: false,
      createdAt: now,
      updatedAt: now,
    );
    
    final id = await _notificationDao.insertNotification(notification);
    return _notificationDao.getNotificationById(id);
  }
  
  // Send event registration notification
  Future<void> sendEventRegistrationNotification(
    int userId, 
    int eventId, 
    String eventTitle
  ) async {
    final title = 'Registration Successful';
    final message = 'You have successfully registered for $eventTitle';
    
    await _showNotification(title, message);
    await _storeNotification(userId, title, message, eventId: eventId);
  }
  
  // Send registration status notification
  Future<void> sendRegistrationStatusNotification(
    int userId, 
    int eventId, 
    String eventTitle, 
    String status
  ) async {
    final title = 'Registration $status';
    final message = 'Your registration for $eventTitle has been $status';
    
    await _showNotification(title, message);
    await _storeNotification(userId, title, message, eventId: eventId);
  }
  
  // Send event reminder notification
  Future<void> sendEventReminderNotification(
    int userId, 
    int eventId, 
    String eventTitle,
    String eventTime
  ) async {
    final title = 'Event Reminder';
    final message = '$eventTitle is starting at $eventTime';
    
    await _showNotification(title, message);
    await _storeNotification(userId, title, message, eventId: eventId);
  }
  
  // Send check-in confirmation notification
  Future<void> sendCheckInConfirmationNotification(
    int userId, 
    int eventId, 
    String eventTitle
  ) async {
    final title = 'Check-in Successful';
    final message = 'You have successfully checked in to $eventTitle';
    
    await _showNotification(title, message);
    await _storeNotification(userId, title, message, eventId: eventId);
  }
  
  // Get all notifications for a user
  Future<List<AppNotification>> getUserNotifications(int userId) async {
    return _notificationDao.getNotificationsByUserId(userId);
  }
  
  // Get unread notifications for a user
  Future<List<AppNotification>> getUnreadNotifications(int userId) async {
    return _notificationDao.getUnreadNotificationsByUserId(userId);
  }
  
  // Mark notification as read
  Future<bool> markNotificationAsRead(int notificationId) async {
    final result = await _notificationDao.markAsRead(notificationId);
    return result > 0;
  }
  
  // Mark all notifications as read
  Future<bool> markAllNotificationsAsRead(int userId) async {
    final result = await _notificationDao.markAllAsRead(userId);
    return result > 0;
  }
}