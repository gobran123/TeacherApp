class TeacherModel {
  final String? id;
  final String userId;
  final String phoneNumber;
  final String fullName;
  final String teacherCode;
  final String? email;
  final String? profileImage;
  final bool isActive;
  final String? fcmToken;
  final String? schoolId;
  final List<String> subjects;
  final List<String> classes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  TeacherModel({
    this.id,
    required this.userId,
    required this.phoneNumber,
    required this.fullName,
    required this.teacherCode,
    this.email,
    this.profileImage,
    this.isActive = true,
    this.fcmToken,
    this.schoolId,
    this.subjects = const [],
    this.classes = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'phone_number': phoneNumber,
      'full_name': fullName,
      'teacher_code': teacherCode,
      'email': email,
      'profile_image': profileImage,
      'is_active': isActive,
      'fcm_token': fcmToken,
      'school_id': schoolId,
      'subjects': subjects,
      'classes': classes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    return TeacherModel(
      id: map['id']?.toString(),
      userId: map['user_id'] ?? '',
      phoneNumber: map['phone_number'] ?? '',
      fullName: map['full_name'] ?? '',
      teacherCode: map['teacher_code'] ?? '',
      email: map['email'],
      profileImage: map['profile_image'],
      isActive: map['is_active'] ?? true,
      fcmToken: map['fcm_token'],
      schoolId: map['school_id'],
      subjects: List<String>.from(map['subjects'] ?? []),
      classes: List<String>.from(map['classes'] ?? []),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }

  TeacherModel copyWith({
    String? id,
    String? userId,
    String? phoneNumber,
    String? fullName,
    String? teacherCode,
    String? email,
    String? profileImage,
    bool? isActive,
    String? fcmToken,
    String? schoolId,
    List<String>? subjects,
    List<String>? classes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TeacherModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fullName: fullName ?? this.fullName,
      teacherCode: teacherCode ?? this.teacherCode,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      fcmToken: fcmToken ?? this.fcmToken,
      schoolId: schoolId ?? this.schoolId,
      subjects: subjects ?? this.subjects,
      classes: classes ?? this.classes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}