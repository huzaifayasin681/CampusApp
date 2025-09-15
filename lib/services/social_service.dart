// lib/services/social_service.dart
import 'package:share_plus/share_plus.dart';
import '../models/event.dart';

class SocialService {
  // Share event details to social media
  Future<void> shareEvent(Event event) async {
    final String shareText = '''
Check out this event: ${event.title}

${event.description}

Date: ${event.eventDate}
Time: ${event.startTime} - ${event.endTime}
Location: ${event.location}

Join me at this event!
''';

    await Share.share(shareText, subject: 'Join me at ${event.title}!');
  }
  
  // Generate a shareable link for an event
  String generateEventShareLink(int eventId) {
    // In a real app, this would generate a deep link
    return 'campuscommunity://events/$eventId';
  }
}