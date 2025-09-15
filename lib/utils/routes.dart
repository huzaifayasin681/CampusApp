// lib/utils/routes.dart
import 'package:flutter/material.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/signup_screen.dart';
import '../views/auth/profile_screen.dart';
import '../views/events/event_list_screen.dart';
import '../views/events/event_detail_screen.dart';
import '../views/events/event_create_screen.dart';
import '../views/events/event_search_screen.dart';
import '../views/qr/qr_generator_screen.dart';
import '../views/qr/qr_scanner_screen.dart';
import '../views/analytics/analytics_dashboard.dart';
import '../views/notifications/notification_screen.dart';
import '../views/home_screen.dart';

class AppRoutes {
  static const String home = '/home';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String profile = '/profile';
  static const String eventList = '/events';
  static const String eventDetail = '/events/detail';
  static const String eventCreate = '/events/create';
  static const String eventSearch = '/events/search';
  static const String qrGenerator = '/qr/generator';
  static const String qrScanner = '/qr/scanner';
  static const String analytics = '/analytics';
  static const String notifications = '/notifications';

  static final Map<String, WidgetBuilder> routes = {
    home: (context) => const HomeScreen(),
    login: (context) => const LoginScreen(),
    signup: (context) => const SignupScreen(),
    profile: (context) => const ProfileScreen(),
    eventList: (context) => const EventListScreen(),
    eventDetail: (context) => const EventDetailScreen(),
    eventCreate: (context) => const EventCreateScreen(),
    eventSearch: (context) => const EventSearchScreen(),
    qrGenerator: (context) => QrGeneratorScreen(eventId: 0), // Usually called with parameters
    qrScanner: (context) => const QrScannerScreen(),
    analytics: (context) => const AnalyticsDashboard(),
    notifications: (context) => const NotificationScreen(),
  };
}