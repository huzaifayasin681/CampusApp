// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/event_controller.dart';
// import 'controllers/notification_controller.dart';
import './views/controllers/notification_controller.dart';
import 'controllers/analytics_controller.dart';
import 'services/notification_service.dart';
import 'database/app_database.dart';
import 'app.dart';
// import 'utils/sample_data.dart';

Future<void> main() async {
  // Ensure Flutter widgets are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize the database
  await _initializeDatabase();
  
  // Load sample data for testing (comment out in production)
  // await SampleData.initializeTestData();
  
  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.init();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => EventController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => AnalyticsController()),
      ],
      child: const CampusCommunityApp(),
    ),
  );
}

Future<void> _initializeDatabase() async {
  // Get database instance to create tables
  final db = await AppDatabase.instance.database;
}