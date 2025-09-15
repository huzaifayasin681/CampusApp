// lib/models/user.dart
class User {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String? studentId;
  final String? profileImage;
  final String userType; // 'student' or 'organizer'
  final String createdAt;
  final String updatedAt;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.studentId,
    this.profileImage,
    required this.userType,
    required this.createdAt,
    required this.updatedAt,
  });

  User copy({
    int? id,
    String? name,
    String? email,
    String? password,
    String? studentId,
    String? profileImage,
    String? userType,
    String? createdAt,
    String? updatedAt,
  }) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        password: password ?? this.password,
        studentId: studentId ?? this.studentId,
        profileImage: profileImage ?? this.profileImage,
        userType: userType ?? this.userType,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static User fromMap(Map<String, dynamic> map) => User(
        id: map['id'],
        name: map['name'],
        email: map['email'],
        password: map['password'],
        studentId: map['student_id'],
        profileImage: map['profile_image'],
        userType: map['user_type'],
        createdAt: map['created_at'],
        updatedAt: map['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'password': password,
        'student_id': studentId,
        'profile_image': profileImage,
        'user_type': userType,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };
}