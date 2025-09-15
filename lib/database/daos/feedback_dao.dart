// lib/database/daos/feedback_dao.dart
import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../services/analytics_service.dart';

class FeedbackDao {
  static const table = 'feedbacks';

  // Create
  Future<int> insertFeedback(EventFeedback feedback) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(table, feedback.toMap());
  }

  // Read
  Future<EventFeedback?> getFeedbackById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return EventFeedback.fromMap(maps.first);
    }
    return null;
  }

  Future<List<EventFeedback>> getFeedbacksByEventId(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'event_id = ?',
      whereArgs: [eventId],
    );
    
    return result.map((map) => EventFeedback.fromMap(map)).toList();
  }

  Future<EventFeedback?> getFeedbackByEventAndUser(int eventId, int userId) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'event_id = ? AND user_id = ?',
      whereArgs: [eventId, userId],
    );

    if (maps.isNotEmpty) {
      return EventFeedback.fromMap(maps.first);
    }
    return null;
  }

  // Calculate average rating for an event
  Future<double> getAverageRatingForEvent(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      'SELECT AVG(rating) as average FROM $table WHERE event_id = ?',
      [eventId],
    );
    
    return result.first['average'] == null 
        ? 0.0 
        : double.parse(result.first['average'].toString());
  }

  // Get rating distribution for an event
  Future<Map<int, int>> getRatingDistribution(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      'SELECT rating, COUNT(*) as count FROM $table WHERE event_id = ? GROUP BY rating',
      [eventId],
    );
    
    final distribution = <int, int>{};
    for (int i = 1; i <= 5; i++) {
      distribution[i] = 0;
    }
    
    for (var row in result) {
      final rating = (row['rating'] as num).toInt();
      distribution[rating] = (row['count'] as num).toInt();
    }
    
    return distribution;
  }

  // Update
  Future<int> updateFeedback(EventFeedback feedback) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      feedback.toMap(),
      where: 'id = ?',
      whereArgs: [feedback.id],
    );
  }

  // Delete
  Future<int> deleteFeedback(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}