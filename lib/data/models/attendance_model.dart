class AttendanceModel {
  final int? id;
  final int studentId;
  final int classId;
  final DateTime date;
  final bool isPresent;
  final String? notes;
  final DateTime createdAt;

  AttendanceModel({
    this.id,
    required this.studentId,
    required this.classId,
    required this.date,
    required this.isPresent,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD
      'is_present': isPresent ? 1 : 0,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      classId: map['class_id'] ?? 0,
      date: DateTime.parse(map['date']),
      isPresent: map['is_present'] == 1,
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}