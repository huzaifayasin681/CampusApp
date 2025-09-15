// lib/views/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/event_controller.dart';
// import '../controllers/notification_controller.dart';
import './controllers/notification_controller.dart';
import 'events/event_list_screen.dart';
import 'auth/profile_screen.dart';
import 'notifications/notification_screen.dart';
import 'analytics/analytics_dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final authController = Provider.of<AuthController>(context, listen: false);
    final user = authController.currentUser;
    
    if (user != null) {
      final eventController = Provider.of<EventController>(context, listen: false);
      final notificationController = Provider.of<NotificationController>(context, listen: false);
      
      await eventController.loadEvents();
      await notificationController.loadUserNotifications(user.id!);
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getPage() {
    switch (_selectedIndex) {
      case 0:
        return const EventListScreen();
      case 1:
        final user = Provider.of<AuthController>(context).currentUser;
        return user?.userType == 'organizer'
            ? const AnalyticsDashboard()
            : const EventListScreen(showMyEvents: true);
      case 2:
        return const NotificationScreen();
      case 3:
        return const ProfileScreen();
      default:
        return const EventListScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationController = Provider.of<NotificationController>(context);
    final authController = Provider.of<AuthController>(context);
    final user = authController.currentUser;
    
    return Scaffold(
      body: _getPage(),
      floatingActionButton: _selectedIndex == 0 && user?.userType == 'organizer'
          ? FloatingActionButton(
              onPressed: () {
                Navigator.pushNamed(context, '/events/create');
              },
              backgroundColor: Theme.of(context).primaryColor,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.event),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(user?.userType == 'organizer' ? Icons.analytics : Icons.bookmark),
            label: user?.userType == 'organizer' ? 'Analytics' : 'My Events',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: notificationController.unreadCount > 0,
              label: Text(notificationController.unreadCount.toString()),
              child: const Icon(Icons.notifications),
            ),
            label: 'Notifications',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
      ),
    );
  }
}