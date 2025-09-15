// lib/database/daos/attendance_dao.dart
import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../models/attendance.dart';

class AttendanceDao {
  static const table = 'attendances';

  // Create
  Future<int> insertAttendance(Attendance attendance) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(table, attendance.toMap());
  }

  // Read
  Future<Attendance?> getAttendanceById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Attendance.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Attendance>> getAttendancesByEventId(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'event_id = ?',
      whereArgs: [eventId],
    );
    
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAttendancesByUserId(int userId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<Attendance?> getAttendanceByEventAndUser(int eventId, int userId) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'event_id = ? AND user_id = ?',
      whereArgs: [eventId, userId],
    );

    if (maps.isNotEmpty) {
      return Attendance.fromMap(maps.first);
    }
    return null;
  }

  // Count attendees for analytics
  Future<int> countAttendeesByEvent(int eventId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM $table WHERE event_id = ?',
      [eventId],
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Get attendance rate for an event (attendees / registrations)
  Future<double> getAttendanceRate(int eventId) async {
    final db = await AppDatabase.instance.database;
    
    // Get attendees count
    final attendeesResult = await db.rawQuery(
      'SELECT COUNT(*) FROM $table WHERE event_id = ?',
      [eventId],
    );
    final attendeesCount = Sqflite.firstIntValue(attendeesResult) ?? 0;
    
    // Get registrations count
    final registrationsResult = await db.rawQuery(
      'SELECT COUNT(*) FROM registrations WHERE event_id = ? AND status = ?',
      [eventId, 'approved'],
    );
    final registrationsCount = Sqflite.firstIntValue(registrationsResult) ?? 0;
    
    if (registrationsCount == 0) {
      return 0.0;
    }
    
    return attendeesCount / registrationsCount;
  }

  // Update
  Future<int> updateAttendance(Attendance attendance) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      attendance.toMap(),
      where: 'id = ?',
      whereArgs: [attendance.id],
    );
  }

  // Delete
  Future<int> deleteAttendance(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}