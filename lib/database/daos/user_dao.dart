// lib/database/daos/user_dao.dart
import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../models/user.dart';

class UserDao {
  static const table = 'users';

  // Create
  Future<int> insertUser(User user) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(table, user.toMap());
  }

  // Read
  Future<User?> getUserById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      table,
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await AppDatabase.instance.database;
    final result = await db.query(table);
    
    return result.map((map) => User.fromMap(map)).toList();
  }

  // Update
  Future<int> updateUser(User user) async {
    final db = await AppDatabase.instance.database;
    return await db.update(
      table,
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // Delete
  Future<int> deleteUser(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}