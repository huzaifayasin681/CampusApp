// lib/database/app_database.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('campus_community.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Create all tables
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const boolType = 'INTEGER NOT NULL'; // SQLite doesn't have boolean
    const textTypeNullable = 'TEXT';
    const intTypeNullable = 'INTEGER';
    const realType = 'REAL NOT NULL';

    // User table
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        name $textType,
        email $textType,
        password $textType,
        student_id $textTypeNullable,
        profile_image $textTypeNullable,
        user_type $textType,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Event table
    await db.execute('''
      CREATE TABLE events (
        id $idType,
        title $textType,
        description $textType,
        location $textType,
        event_date $textType,
        start_time $textType,
        end_time $textType,
        organizer_id $intType,
        max_participants $intTypeNullable,
        category $textTypeNullable,
        image $textTypeNullable,
        is_active $boolType,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Registration table
    await db.execute('''
      CREATE TABLE registrations (
        id $idType,
        event_id $intType,
        user_id $intType,
        registration_date $textType,
        status $textType,
        qr_code $textType,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Attendance table
    await db.execute('''
      CREATE TABLE attendances (
        id $idType,
        event_id $intType,
        user_id $intType,
        check_in_time $textType,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Notification table
    await db.execute('''
      CREATE TABLE notifications (
        id $idType,
        user_id $intType,
        title $textType,
        message $textType,
        event_id $intTypeNullable,
        is_read $boolType,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE
      )
    ''');

    // Event feedback table
    await db.execute('''
      CREATE TABLE feedbacks (
        id $idType,
        event_id $intType,
        user_id $intType,
        rating $realType,
        comment $textTypeNullable,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // Close database connection
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}