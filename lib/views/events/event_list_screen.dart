// lib/views/events/event_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/event_controller.dart';
import '../../models/event.dart';
import '../widgets/event_card.dart';
import '../widgets/loading_indicator.dart';
import '../../utils/route_handler.dart'; // Import the route handler
import 'event_detail_screen.dart';

class EventListScreen extends StatefulWidget {
  final bool showMyEvents;
  
  const EventListScreen({Key? key, this.showMyEvents = false}) : super(key: key);

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  String _selectedCategory = 'All';
  DateTime? _selectedDate;
  String _selectedLocation = 'All';
  
  final List<String> _categories = ['All', 'Academic', 'Social', 'Sports', 'Career', 'Others'];
  final List<String> _locations = ['All', 'Main Hall', 'Library', 'Sports Complex', 'Cafeteria', 'Others'];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final eventController = Provider.of<EventController>(context, listen: false);
    if (widget.showMyEvents) {
      final user = Provider.of<AuthController>(context, listen: false).currentUser;
      if (user != null) {
        if (user.userType == 'organizer') {
          await eventController.loadOrganizerEvents(user.id!);
        } else {
          await eventController.loadUserRegistrations(user.id!);
          // Logic to show events for which the user has registrations would go here
          // For simplicity, we'll just show all events for now
          await eventController.loadEvents();
        }
      }
    } else {
      await eventController.loadEvents();
    }
  }

  Future<void> _filterEvents() async {
    final eventController = Provider.of<EventController>(context, listen: false);
    
    // Reset to all events
    await eventController.loadEvents();
    
    // Apply category filter
    if (_selectedCategory != 'All') {
      await eventController.filterEventsByCategory(_selectedCategory);
    }
    
    // Apply date filter
    if (_selectedDate != null) {
      final dateString = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      await eventController.filterEventsByDate(dateString);
    }
    
    // Apply location filter
    if (_selectedLocation != 'All') {
      await eventController.filterEventsByLocation(_selectedLocation);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)), // Allow past events
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _filterEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventController = Provider.of<EventController>(context);
    final events = eventController.events;
    final isLoading = eventController.isLoading;
    
    final title = widget.showMyEvents
        ? Provider.of<AuthController>(context).currentUser?.userType == 'organizer'
            ? 'Your Events'
            : 'My Registrations'
        : 'Campus Events';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // This can also be intercepted if search is coming soon
              Navigator.pushNamed(context, '/events/search');
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterBottomSheet();
            },
          ),
        ],
      ),
      // Use the floating action button to add a new event
      floatingActionButton: FloatingActionButton(
        onPressed: () => navigateToEventCreate(context), // Use our interceptor method
        child: const Icon(Icons.add),
        tooltip: 'Create Event',
      ),
      body: RefreshIndicator(
        onRefresh: _loadEvents,
        child: Column(
          children: [
            // Offline banner if needed
            if (eventController.isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                color: Colors.orange,
                child: Row(
                  children: const [
                    Icon(Icons.wifi_off, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You are offline. Some features may not be available.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              
            // Event list  
            Expanded(
              child: isLoading
                ? const Center(child: LoadingIndicator())
                : events.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.event_busy, size: 80, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'No events found',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (widget.showMyEvents && Provider.of<AuthController>(context).currentUser?.userType == 'student')
                            const Text(
                              'You haven\'t registered for any events yet',
                              textAlign: TextAlign.center,
                            )
                          else if (widget.showMyEvents && Provider.of<AuthController>(context).currentUser?.userType == 'organizer')
                            const Text(
                              'You haven\'t created any events yet',
                              textAlign: TextAlign.center,
                            )
                          else
                            const Text(
                              'No events match your filters',
                              textAlign: TextAlign.center,
                            ),
                          const SizedBox(height: 24),
                          if (!widget.showMyEvents)
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedCategory = 'All';
                                  _selectedDate = null;
                                  _selectedLocation = 'All';
                                });
                                _loadEvents();
                              },
                              child: const Text('Clear Filters'),
                            ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        return EventCard(
                          event: event,
                          onTap: () {
                            eventController.selectEvent(event);
                            Navigator.pushNamed(context, '/events/detail');
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Events',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = 'All';
                              _selectedDate = null;
                              _selectedLocation = 'All';
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Category filter
                    const Text('Category:'),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((category) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category),
                              selected: _selectedCategory == category,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = selected ? category : 'All';
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Date filter
                    const Text('Date:'),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _selectedDate != null
                            ? DateFormat('MMMM d, yyyy').format(_selectedDate!)
                            : 'All dates',
                      ),
                      trailing: _selectedDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _selectedDate = null;
                                });
                              },
                            )
                          : null,
                      onTap: () => _selectDate(context),
                    ),
                    const SizedBox(height: 16),

                    // Location filter
                    const Text('Location:'),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _locations.map((location) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(location),
                              selected: _selectedLocation == location,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedLocation = selected ? location : 'All';
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Apply button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _filterEvents();
                        },
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}