enum BehaviorType {
  positive, // إيجابي
  negative, // سلبي
  warning, // تحذير
  pledge, // تعهد
  morningDelay // التأخير الصباحي
}

class BehaviorModel {
  final int? id;
  final int studentId;
  final int classId;
  final String teacherId; // المدرس
  final BehaviorType type;
  final String title; // اسم السلوك
  final String description; // تفاصيل السلوك
  final int points; // النقاط
  final DateTime date; // التاريخ
  final DateTime? specificDate; // تاريخ محدد
  final String? notes; // ملاحظات
  final DateTime createdAt;

  BehaviorModel({
    this.id,
    required this.studentId,
    required this.classId,
    required this.teacherId,
    required this.type,
    required this.title,
    required this.description,
    required this.points,
    required this.date,
    this.specificDate,
    this.notes,
    required this.createdAt,
  });

  factory BehaviorModel.fromMap(Map<String, dynamic> map) {
    return BehaviorModel(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      classId: map['class_id'] as int,
      teacherId: map['teacher_id'] as String,
      type: BehaviorType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'] as String,
        orElse: () => BehaviorType.positive,
      ),
      title: map['title'] as String,
      description: map['description'] as String,
      points: map['points'] as int,
      date: DateTime.parse(map['date'] as String),
      specificDate: map['specific_date'] != null ? DateTime.parse(map['specific_date'] as String) : null,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'teacher_id': teacherId,
      'type': type.toString().split('.').last,
      'title': title,
      'description': description,
      'points': points,
      'date': date.toIso8601String().split('T')[0],
      'specific_date': specificDate?.toIso8601String().split('T')[0],
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}