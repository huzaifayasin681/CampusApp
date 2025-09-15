// lib/views/events/event_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../controllers/auth_controller.dart';
import '../../controllers/event_controller.dart';
import '../../models/event.dart';
import '../../services/social_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/loading_indicator.dart';
import '../qr/qr_generator_screen.dart';
import '../qr/qr_scanner_screen.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({Key? key}) : super(key: key);

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final SocialService _socialService = SocialService();
  bool _isRegistered = false;
  bool _hasCheckedIn = false;
  
  @override
  void initState() {
    super.initState();
    _checkRegistrationStatus();
  }
  
  Future<void> _checkRegistrationStatus() async {
    final eventController = Provider.of<EventController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final event = eventController.selectedEvent;
    final user = authController.currentUser;
    
    if (event != null && user != null) {
      // In a real app, check if the user is registered for this event
      // This would query the registrations for this user and event
      // For now, we'll just use a placeholder
      final registrations = await eventController.loadUserRegistrations(user.id!);
      
      setState(() {
        // Check if user is registered for this specific event
        _isRegistered = eventController.registrations.any(
          (registration) => registration.eventId == event.id && registration.userId == user.id
        );
        
        // In a real app, also check if user has already checked in
        _hasCheckedIn = false; // Placeholder logic
      });
    }
  }
  
  Future<void> _registerForEvent() async {
    final eventController = Provider.of<EventController>(context, listen: false);
    final authController = Provider.of<AuthController>(context, listen: false);
    final event = eventController.selectedEvent;
    final user = authController.currentUser;
    
    if (event != null && user != null) {
      final success = await eventController.registerForEvent(event.id!, user.id!);
      
      if (success && mounted) {
        setState(() {
          _isRegistered = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully registered for the event')),
        );
      }
    }
  }
  
  void _shareEvent() {
    final event = Provider.of<EventController>(context, listen: false).selectedEvent;
    if (event != null) {
      _socialService.shareEvent(event);
    }
  }
  
  void _showQRCode() {
    final event = Provider.of<EventController>(context, listen: false).selectedEvent;
    if (event != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QrGeneratorScreen(eventId: event.id!),
        ),
      );
    }
  }
  
  void _scanQRCode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const QrScannerScreen(),
      ),
    );
  }

  Widget _buildEventImage(String imagePath) {
    // If the path starts with 'assets/', it's an asset image
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
      );
    } 
    // Otherwise, it's a file path from the device
    else {
      try {
        return Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // In case of error loading the file, show placeholder
            return Container(
              color: Colors.grey[300],
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  size: 48,
                  color: Colors.red,
                ),
              ),
            );
          },
        );
      } catch (e) {
        // Fallback for any other errors
        return Container(
          color: Colors.grey[300],
          child: const Center(
            child: Icon(
              Icons.error,
              size: 48,
              color: Colors.red,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventController = Provider.of<EventController>(context);
    final authController = Provider.of<AuthController>(context);
    final event = eventController.selectedEvent;
    final user = authController.currentUser;
    
    if (event == null) {
      return const Scaffold(
        body: Center(
          child: Text('Event not found'),
        ),
      );
    }
    
    final isOrganizer = user?.id == event.organizerId;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareEvent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event image
            SizedBox(
              width: double.infinity,
              height: 200,
              child: event.image != null
                  ? _buildEventImage(event.image!)
                  : Container(
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.event,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
            ),
            
            // Event details
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Category chip
                  if (event.category != null)
                    Chip(
                      label: Text(event.category!),
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    ),
                  const SizedBox(height: 16),
                  
                  // Date and time
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      DateFormat('MMMM d, yyyy').format(DateTime.parse(event.eventDate)),
                    ),
                    subtitle: Text('${event.startTime} - ${event.endTime}'),
                  ),
                  
                  // Location
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_on),
                    title: Text(event.location),
                  ),
                  
                  // Organizer
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person),
                    title: const Text('Organizer'),
                    subtitle: Text(isOrganizer ? 'You' : 'Event Organizer'),
                  ),
                  
                  const Divider(),
                  
                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(event.description),
                  const SizedBox(height: 24),
                  
                  // Registration limit
                  if (event.maxParticipants != null)
                    Text(
                      'Limited to ${event.maxParticipants} participants',
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  const SizedBox(height: 24),
                  
                  // Register button for students
                  if (!isOrganizer && user?.userType == 'student')
                    _isRegistered
                        ? Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(Icons.check_circle, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text(
                                      'You are registered for this event!',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                label: 'Show QR Code',
                                icon: Icons.qr_code,
                                onPressed: _showQRCode,
                              ),
                              if (_hasCheckedIn)
                                Container(
                                  margin: const EdgeInsets.only(top: 16),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: const [
                                      Icon(Icons.check_circle, color: Colors.blue),
                                      SizedBox(width: 8),
                                      Text(
                                        'You have checked in to this event!',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          )
                        : eventController.isLoading
                            ? const LoadingIndicator()
                            : CustomButton(
                                label: 'Register for Event',
                                icon: Icons.app_registration,
                                onPressed: _registerForEvent,
                              ),
                  
                  // QR Scanner for organizers
                  if (isOrganizer)
                    CustomButton(
                      label: 'Scan QR Code',
                      icon: Icons.qr_code_scanner,
                      onPressed: _scanQRCode,
                      color: Colors.blue,
                    ),
                  
                  const SizedBox(height: 16),
                  
                  // Error message
                  if (eventController.errorMessage.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        eventController.errorMessage,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}