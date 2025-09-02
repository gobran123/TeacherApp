class ExamModel {
  final int? id;
  final String name;
  final String subject;
  final String className;
  final int classId;
  final String teacherName;
  final String type; // monthly, midterm, final_exam, quiz, assignment, project, oral, practical
  final DateTime date;
  final double totalMarks;
  final int duration; // بالدقائق
  final String? instructions;
  final String status; // scheduled, ongoing, completed, cancelled, postponed
  final DateTime createdAt;

  ExamModel({
    this.id,
    required this.name,
    required this.subject,
    required this.className,
    required this.classId,
    required this.teacherName,
    required this.type,
    required this.date,
    this.totalMarks = 100.0,
    this.duration = 60,
    this.instructions,
    this.status = 'scheduled',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subject': subject,
      'class_name': className,
      'class_id': classId,
      'teacher_name': teacherName,
      'type': type,
      'date': date.toIso8601String(),
      'total_marks': totalMarks,
      'duration': duration,
      'instructions': instructions,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ExamModel.fromMap(Map<String, dynamic> map) {
    return ExamModel(
      id: map['id'],
      name: map['name'] ?? '',
      subject: map['subject'] ?? '',
      className: map['class_name'] ?? '',
      classId: map['class_id'] ?? 0,
      teacherName: map['teacher_name'] ?? '',
      type: map['type'] ?? 'monthly',
      date: DateTime.parse(map['date']),
      totalMarks: map['total_marks']?.toDouble() ?? 100.0,
      duration: map['duration'] ?? 60,
      instructions: map['instructions'],
      status: map['status'] ?? 'scheduled',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  ExamModel copyWith({
    int? id,
    String? name,
    String? subject,
    String? className,
    int? classId,
    String? teacherName,
    String? type,
    DateTime? date,
    double? totalMarks,
    int? duration,
    String? instructions,
    String? status,
    DateTime? createdAt,
  }) {
    return ExamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      className: className ?? this.className,
      classId: classId ?? this.classId,
      teacherName: teacherName ?? this.teacherName,
      type: type ?? this.type,
      date: date ?? this.date,
      totalMarks: totalMarks ?? this.totalMarks,
      duration: duration ?? this.duration,
      instructions: instructions ?? this.instructions,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}