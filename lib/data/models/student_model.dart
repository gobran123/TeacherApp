class StudentModel {
  final int? id;
  final String name;
  final String nameEnglish;
  final String studentId;
  final String studentCode; // الكود
  final int classId;
  final String className; // الصف
  final String section; // الشعبة
  final String department; // القسم
  final String stage; // المرحلة
  final String? phoneNumber;
  final String? parentPhone;
  final String? notes; // ملاحظات
  final DateTime createdAt;

  StudentModel({
    this.id,
    required this.name,
    required this.nameEnglish,
    required this.studentId,
    required this.studentCode,
    required this.classId,
    required this.className,
    required this.section,
    required this.department,
    required this.stage,
    this.phoneNumber,
    this.parentPhone,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_english': nameEnglish,
      'student_id': studentId,
      'student_code': studentCode,
      'class_id': classId,
      'class_name': className,
      'section': section,
      'department': department,
      'stage': stage,
      'phone_number': phoneNumber,
      'parent_phone': parentPhone,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'],
      name: map['name'] ?? '',
      nameEnglish: map['name_english'] ?? '',
      studentId: map['student_id'] ?? '',
      studentCode: map['student_code'] ?? '',
      classId: map['class_id'] ?? 0,
      className: map['class_name'] ?? '',
      section: map['section'] ?? '',
      department: map['department'] ?? '',
      stage: map['stage'] ?? '',
      phoneNumber: map['phone_number'],
      parentPhone: map['parent_phone'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}