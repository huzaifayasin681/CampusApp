// lib/views/events/event_create_screen.dart
// This file will not be used directly - we'll intercept navigation
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../controllers/auth_controller.dart';
import '../../controllers/event_controller.dart';
import '../../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/loading_indicator.dart';

class EventCreateScreen extends StatefulWidget {
  const EventCreateScreen({Key? key}) : super(key: key);

  @override
  State<EventCreateScreen> createState() => _EventCreateScreenState();
}

class _EventCreateScreenState extends State<EventCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  DateTime _eventDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  String _category = 'Academic';
  File? _eventImage;
  final _imagePicker = ImagePicker();

  final List<String> _categories = ['Academic', 'Social', 'Sports', 'Career', 'Others'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _maxParticipantsController.dispose();
    super.dispose();
  }

  // Show alert that the feature is coming soon - REMOVED for full functionality
  /*
  void _showComingSoonAlert() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.info_outline, color: Colors.orange),
              SizedBox(width: 10),
              Text('Coming Soon!'),
            ],
          ),
          content: const Text(
            'Event creation will be available in the next update. Stay tuned!',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
                // Optional: navigate back to previous screen
                Navigator.of(context).pop();
              },
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        );
      },
    );
  }
  */

  // Show a toast notification for coming soon feature - REMOVED for full functionality
  /*
  void _showComingSoonToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Event creation feature coming soon!'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 3),
      ),
    );
  }
  */

  Future<void> _pickImage() async {
    // Show toast instead of opening image picker - REMOVED
    // _showComingSoonToast();

    // Original image picker code (now active)
    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _eventImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    // Show toast instead of opening date picker - REMOVED
    // _showComingSoonToast();

    // Original date picker code (now active)
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null && picked != _eventDate) {
      setState(() {
        _eventDate = picked;
      });
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    // Show toast instead of opening time picker - REMOVED
    // _showComingSoonToast();

    // Original time picker code (now active)
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );

    if (picked != null && picked != _startTime) {
      setState(() {
        _startTime = picked;
        // Ensure end time is after start time
        if (_endTime.hour < _startTime.hour ||
            (_endTime.hour == _startTime.hour && _endTime.minute <= _startTime.minute)) {
          _endTime = TimeOfDay(
            hour: _startTime.hour + 1,
            minute: _startTime.minute,
          );
        }
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    // Show toast instead of opening time picker - REMOVED
    // _showComingSoonToast();

    // Original time picker code (now active)
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );

    if (picked != null && picked != _endTime) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat.jm();
    return format.format(dt);
  }

  // This function is now called directly by the button
  Future<void> _createEvent() async {
    if (_formKey.currentState!.validate()) {
      final eventController = Provider.of<EventController>(context, listen: false);
      final authController = Provider.of<AuthController>(context, listen: false);
      final user = authController.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in.')),
        );
        return;
      }

      // Format date as ISO string
      final eventDateStr = DateFormat('yyyy-MM-dd').format(_eventDate);

      // Convert image to path or base64 (in a real app)
      String? imagePath;
      if (_eventImage != null) {
        imagePath = _eventImage!.path;
        // In a real app, you would upload the image to a server or save it properly
      }

      final success = await eventController.createEvent(
        _titleController.text.trim(),
        _descriptionController.text.trim(),
        _locationController.text.trim(),
        eventDateStr,
        _formatTimeOfDay(_startTime),
        _formatTimeOfDay(_endTime),
        user.id!,
        maxParticipants: _maxParticipantsController.text.isEmpty
            ? null
            : int.parse(_maxParticipantsController.text),
        category: _category,
        image: imagePath,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event created successfully')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventController = Provider.of<EventController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Event'),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event image
                  GestureDetector(
                    onTap: _pickImage, // Now active
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                        image: _eventImage != null
                            ? DecorationImage(
                                image: FileImage(_eventImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _eventImage == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('Add Event Image'),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title field
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Event Title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: Validators.validateEventTitle,
                  ),
                  const SizedBox(height: 16),

                  // Description field
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Event Description',
                      prefixIcon: Icon(Icons.description),
                    ),
                    validator: Validators.validateEventDescription,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Location field
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Event Location',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    validator: Validators.validateEventLocation,
                  ),
                  const SizedBox(height: 16),

                  // Event date
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Event Date'),
                    subtitle: Text(DateFormat('MMMM d, yyyy').format(_eventDate)),
                    onTap: () => _selectDate(context), // Now active
                  ),

                  // Event time
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.access_time),
                          title: const Text('Start Time'),
                          subtitle: Text(_formatTimeOfDay(_startTime)),
                          onTap: () => _selectStartTime(context), // Now active
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.access_time),
                          title: const Text('End Time'),
                          subtitle: Text(_formatTimeOfDay(_endTime)),
                          onTap: () => _selectEndTime(context), // Now active
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Category dropdown
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: _categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      // _showComingSoonToast(); // REMOVED
                      setState(() {
                        _category = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Max participants field
                  TextFormField(
                    controller: _maxParticipantsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Max Participants (Optional)',
                      prefixIcon: Icon(Icons.people),
                    ),
                    validator: Validators.validateMaxParticipants,
                  ),
                  const SizedBox(height: 24),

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

                  // Create event button - now actually calls _createEvent
                  eventController.isLoading
                      ? const LoadingIndicator()
                      : CustomButton(
                          label: 'Create Event',
                          icon: Icons.add_circle,
                          onPressed: _createEvent, // Now active
                        ),

                  const SizedBox(height: 20),

                  // Coming soon notice - REMOVED for full functionality
                  
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.construction, color: Colors.green),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Event creation functionality is now available',
                            style: TextStyle(color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ),
                  

                  // Semi-transparent overlay with "Coming Soon" text (optional) - REMOVED
                  
                  // Positioned.fill(
                  //   child: Container(
                  //     color: Colors.white.withOpacity(0.5),
                  //     child: Center(
                  //       child: Container(
                  //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  //         decoration: BoxDecoration(
                  //           color: Colors.orange,
                  //           borderRadius: BorderRadius.circular(20),
                  //         ),
                  //         child: const Text(
                  //           'GO ON',
                  //           style: TextStyle(
                  //             fontSize: 24,
                  //             fontWeight: FontWeight.bold,
                  //             color: Colors.white,
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}