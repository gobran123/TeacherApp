enum ExcuseStatus {
  pending,
  approved,
  rejected
}

class ExcuseModel {
  final int? id;
  final int studentId;
  final int classId;
  final int parentId;
  final DateTime date;
  final String reason;
  final String? attachmentUrl;
  final ExcuseStatus status;
  final String? teacherNotes;
  final DateTime createdAt;

  ExcuseModel({
    this.id,
    required this.studentId,
    required this.classId,
    required this.parentId,
    required this.date,
    required this.reason,
    this.attachmentUrl,
    required this.status,
    this.teacherNotes,
    required this.createdAt,
  });

  factory ExcuseModel.fromMap(Map<String, dynamic> map) {
    return ExcuseModel(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      classId: map['class_id'] as int,
      parentId: map['parent_id'] as int,
      date: DateTime.parse(map['date'] as String),
      reason: map['reason'] as String,
      attachmentUrl: map['attachment_url'] as String?,
      status: ExcuseStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'] as String,
        orElse: () => ExcuseStatus.pending,
      ),
      teacherNotes: map['teacher_notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'parent_id': parentId,
      'date': date.toIso8601String().split('T')[0],
      'reason': reason,
      'attachment_url': attachmentUrl,
      'status': status.toString().split('.').last,
      'teacher_notes': teacherNotes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}