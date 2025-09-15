// lib/views/events/event_search_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/event_controller.dart';
import '../widgets/event_card.dart';
import '../widgets/loading_indicator.dart';

class EventSearchScreen extends StatefulWidget {
  const EventSearchScreen({Key? key}) : super(key: key);

  @override
  State<EventSearchScreen> createState() => _EventSearchScreenState();
}

class _EventSearchScreenState extends State<EventSearchScreen> {
  final _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }
    
    setState(() {
      _isSearching = true;
    });
    
    final eventController = Provider.of<EventController>(context, listen: false);
    await eventController.loadEvents();
    
    // Filter events based on query
    final events = eventController.events.where((event) {
      final titleMatch = event.title.toLowerCase().contains(query.toLowerCase());
      final descriptionMatch = event.description.toLowerCase().contains(query.toLowerCase());
      final locationMatch = event.location.toLowerCase().contains(query.toLowerCase());
      final categoryMatch = event.category?.toLowerCase().contains(query.toLowerCase()) ?? false;
      return titleMatch || descriptionMatch || locationMatch || categoryMatch;
    }).toList();
    
    setState(() {
      _searchResults = events;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search events...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          onChanged: _performSearch,
          autofocus: true,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            ),
        ],
      ),
      body: _isSearching
          ? const Center(child: LoadingIndicator())
          : _searchResults.isEmpty
              ? Center(
                  child: _searchController.text.isEmpty
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.search, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Search for events',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Try searching by event name, description, location, or category',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off, size: 80, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'No results found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No events found matching "${_searchController.text}"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final event = _searchResults[index];
                    return EventCard(
                      event: event,
                      onTap: () {
                        Provider.of<EventController>(context, listen: false).selectEvent(event);
                        Navigator.pushNamed(context, '/events/detail');
                      },
                    );
                  },
                ),
    );
  }
}