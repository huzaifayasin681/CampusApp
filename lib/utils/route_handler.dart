// lib/utils/route_handler.dart
import 'package:flutter/material.dart';

// This function intercepts navigation to event creation and shows a coming soon alert instead
void navigateToEventCreate(BuildContext context) {
  // Show coming soon alert instead of navigating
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

// Add this function to show a toast message
void showComingSoonToast(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Event creation feature coming soon!'),
      backgroundColor: Colors.orange,
      duration: Duration(seconds: 3),
    ),
  );
}