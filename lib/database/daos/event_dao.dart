// lib/database/daos/event_dao.dart
import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../models/event.dart';

class EventDao {
  static const table = 'events';

  // Create
  Future<int> insertEvent(Event event) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(table, event.toMap());
  }

  // Read
  Future<Event?> getEventById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Event.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Event>> getAllEvents() async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(table);
    
    return result.map((map) => Event.fromMap(map)).toList();
  }

  Future<List<Event>> getEventsByCategory(String category) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'category = ?',
      whereArgs: [category],
    );
    
    return result.map((map) => Event.fromMap(map)).toList();
  }

  Future<List<Event>> getEventsByDate(String date) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'event_date = ?',
      whereArgs: [date],
    );
    
    return result.map((map) => Event.fromMap(map)).toList();
  }

  Future<List<Event>> getEventsByLocation(String location) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'location = ?',
      whereArgs: [location],
    );
    
    return result.map((map) => Event.fromMap(map)).toList();
  }

  Future<List<Event>> getEventsByOrganizer(int organizerId) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(
      table,
      where: 'organizer_id = ?',
      whereArgs: [organizerId],
    );
    
    return result.map((map) => Event.fromMap(map)).toList();
  }

  // Update
  Future<int> updateEvent(Event event) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  // Delete
  Future<int> deleteEvent(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}