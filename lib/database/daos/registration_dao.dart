// lib/database/daos/registration_dao.dart
import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../models/registration.dart';

class RegistrationDao {
  static const table = 'registrations';

  // Create
  Future<int> insertRegistration(Registration registration) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(table, registration.toMap());
  }

  // Read
  Future<Registration?> getRegistrationById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Registration.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Registration>> getRegistrationsByEventId(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'event_id = ?',
      whereArgs: [eventId],
    );
    
    return result.map((map) => Registration.fromMap(map)).toList();
  }

  Future<List<Registration>> getRegistrationsByUserId(int userId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    
    return result.map((map) => Registration.fromMap(map)).toList();
  }

  Future<Registration?> getRegistrationByEventAndUser(int eventId, int userId) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'event_id = ? AND user_id = ?',
      whereArgs: [eventId, userId],
    );

    if (maps.isNotEmpty) {
      return Registration.fromMap(maps.first);
    }
    return null;
  }

  // Get approved registrations count for an event
  Future<int> getApprovedRegistrationsCount(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM $table WHERE event_id = ? AND status = ?',
      [eventId, 'approved'],
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Update
  Future<int> updateRegistration(Registration registration) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      registration.toMap(),
      where: 'id = ?',
      whereArgs: [registration.id],
    );
  }

  // Delete
  Future<int> deleteRegistration(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}