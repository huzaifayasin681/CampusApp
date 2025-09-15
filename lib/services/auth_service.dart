// lib/services/auth_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/user.dart';
import '../database/daos/user_dao.dart';

class AuthService {
  final UserDao _userDao = UserDao();
  
  // Hash password for security
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  // Register a new user
  Future<User?> register(String name, String email, String password, 
      {String? studentId, String userType = 'student'}) async {
    // Check if user already exists
    final existingUser = await _userDao.getUserByEmail(email);
    if (existingUser != null) {
      throw Exception('User with this email already exists');
    }
    
    // Create new user
    final now = DateTime.now().toIso8601String();
    final hashedPassword = _hashPassword(password);
    
    final user = User(
      name: name,
      email: email,
      password: hashedPassword,
      studentId: studentId,
      userType: userType,
      createdAt: now,
      updatedAt: now,
    );
    
    final id = await _userDao.insertUser(user);
    
    // Get the user with the new ID
    return _userDao.getUserById(id);
  }
  
  // Login a user
  Future<User?> login(String email, String password) async {
    final user = await _userDao.getUserByEmail(email);
    if (user == null) {
      throw Exception('User not found');
    }
    
    final hashedPassword = _hashPassword(password);
    if (user.password != hashedPassword) {
      throw Exception('Incorrect password');
    }
    
    // Save user session
    await _saveUserSession(user);
    
    return user;
  }
  
  // Logout current user
  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
  }
  
  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('user_id');
  }
  
  // Get current user
  Future<User?> getCurrentUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId == null) {
      return null;
    }
    
    return _userDao.getUserById(userId);
  }
  
  // Update user profile
  Future<User?> updateProfile(User user) async {
    user = user.copy(updatedAt: DateTime.now().toIso8601String());
    await _userDao.updateUser(user);
    return _userDao.getUserById(user.id!);
  }
  
  // Save user session
  Future<void> _saveUserSession(User user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', user.id!);
  }
}