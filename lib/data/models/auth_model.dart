class UserModel {
  final int? id;
  final String phoneNumber;
  final String name;
  final String role;
  final String? schoolId;
  final String? teacherId;
  final DateTime createdAt;

  UserModel({
    this.id,
    required this.phoneNumber,
    required this.name,
    required this.role,
    this.schoolId,
    this.teacherId,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      phoneNumber: map['phone_number'] as String,
      name: map['name'] as String,
      role: map['role'] as String,
      schoolId: map['school_id'] as String?,
      teacherId: map['teacher_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'name': name,
      'role': role,
      'school_id': schoolId,
      'teacher_id': teacherId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class SessionModel {
  final int? id;
  final int userId;
  final String token;
  final DateTime expiresAt;
  final DateTime createdAt;

  SessionModel({
    this.id,
    required this.userId,
    required this.token,
    required this.expiresAt,
    required this.createdAt,
  });

  factory SessionModel.fromMap(Map<String, dynamic> map) {
    return SessionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      token: map['token'] as String,
      expiresAt: DateTime.parse(map['expires_at'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'token': token,
      'expires_at': expiresAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}