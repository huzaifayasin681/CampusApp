// lib/database/daos/notification_dao.dart
import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../models/notification.dart';

class NotificationDao {
  static const table = 'notifications';

  // Create
  Future<int> insertNotification(AppNotification notification) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(table, notification.toMap());
  }

  // Read
  Future<AppNotification?> getNotificationById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return AppNotification.fromMap(maps.first);
    }
    return null;
  }

  Future<List<AppNotification>> getNotificationsByUserId(int userId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    
    return result.map((map) => AppNotification.fromMap(map)).toList();
  }

  Future<List<AppNotification>> getUnreadNotificationsByUserId(int userId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'user_id = ? AND is_read = 0',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    
    return result.map((map) => AppNotification.fromMap(map)).toList();
  }

  // Get notifications for a specific event
  Future<List<AppNotification>> getNotificationsByEvent(int userId, int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'user_id = ? AND event_id = ?',
      whereArgs: [userId, eventId],
      orderBy: 'created_at DESC',
    );
    
    return result.map((map) => AppNotification.fromMap(map)).toList();
  }

  // Count unread notifications
  Future<int> countUnreadNotifications(int userId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM $table WHERE user_id = ? AND is_read = 0',
      [userId],
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Update
  Future<int> updateNotification(AppNotification notification) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      notification.toMap(),
      where: 'id = ?',
      whereArgs: [notification.id],
    );
  }

  // Mark notification as read
  Future<int> markAsRead(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mark all notifications as read for a user
  Future<int> markAllAsRead(int userId) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      {'is_read': 1},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // Delete
  Future<int> deleteNotification(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete all notifications for a user
  Future<int> deleteAllNotifications(int userId) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}