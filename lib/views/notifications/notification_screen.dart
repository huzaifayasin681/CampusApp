// lib/views/notifications/notification_screen.dart
import 'package:campus_community_app/views/controllers/notification_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/event_controller.dart';
import '../../models/notification.dart';
import '../widgets/loading_indicator.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }
  
  Future<void> _loadNotifications() async {
    final notificationController = Provider.of<NotificationController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final user = authController.currentUser;
    
    if (user != null) {
      await notificationController.loadUserNotifications(user.id!);
    }
  }
  
  Future<void> _markAllAsRead() async {
    final notificationController = Provider.of<NotificationController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final user = authController.currentUser;
    
    if (user != null) {
      await notificationController.markAllAsRead(user.id!);
    }
  }
  
  Future<void> _markAsRead(int notificationId) async {
    final notificationController = Provider.of<NotificationController>(context, listen: false);
    await notificationController.markAsRead(notificationId);
  }
  
  void _navigateToEvent(int? eventId) {
    if (eventId == null) return;
    
    final eventController = Provider.of<EventController>(context, listen: false);
    eventController.loadEvents().then((_) {
      final events = eventController.events;
      final event = events.firstWhere(
        (e) => e.id == eventId,
        orElse: () => events.first,
      );
      
      eventController.selectEvent(event);
      Navigator.pushNamed(context, '/events/detail');
    });
  }

  @override
  Widget build(BuildContext context) {
    final notificationController = Provider.of<NotificationController>(context);
    final notifications = notificationController.notifications;
    final isLoading = notificationController.isLoading;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: _markAllAsRead,
              tooltip: 'Mark all as read',
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        child: isLoading
            ? const Center(child: LoadingIndicator())
            : notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No notifications',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'You don\'t have any notifications yet',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return _buildNotificationCard(notification);
                    },
                  ),
      ),
    );
  }
  
  Widget _buildNotificationCard(AppNotification notification) {
    final DateTime createdAt = DateTime.parse(notification.createdAt);
    final String timeAgo = _getTimeAgo(createdAt);
    
    return Dismissible(
      key: Key(notification.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        color: Colors.red,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      confirmDismiss: (direction) async {
        // In a real app, you would implement delete functionality
        return false;
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        color: notification.isRead ? null : Theme.of(context).colorScheme.primary.withOpacity(0.1),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: notification.isRead
                ? Colors.grey
                : Theme.of(context).colorScheme.primary,
            child: const Icon(
              Icons.notifications,
              color: Colors.white,
            ),
          ),
          title: Text(
            notification.title,
            style: TextStyle(
              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.message),
              const SizedBox(height: 4),
              Text(
                timeAgo,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          isThreeLine: true,
          onTap: () {
            if (!notification.isRead) {
              _markAsRead(notification.id!);
            }
            
            // Navigate to related event if applicable
            if (notification.eventId != null) {
              _navigateToEvent(notification.eventId);
            }
          },
        ),
      ),
    );
  }
  
  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return difference.inDays == 1
          ? 'Yesterday'
          : DateFormat('MMM d, yyyy').format(dateTime);
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }
}