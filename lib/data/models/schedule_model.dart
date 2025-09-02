class ScheduleModel {
  final int? id;
  final int classId;
  final String subject;
  final String day;
  final String startTime;
  final String endTime;
  final String? room;
  final DateTime createdAt;

  ScheduleModel({
    this.id,
    required this.classId,
    required this.subject,
    required this.day,
    required this.startTime,
    required this.endTime,
    this.room,
    required this.createdAt,
  });

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int?,
      classId: map['class_id'] as int,
      subject: map['subject'] as String,
      day: map['day'] as String,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      room: map['room'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'subject': subject,
      'day': day,
      'start_time': startTime,
      'end_time': endTime,
      'room': room,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ExamScheduleModel {
  final int? id;
  final int classId;
  final String subject;
  final DateTime examDate;
  final String startTime;
  final String endTime;
  final String? room;
  final String? notes;
  final DateTime createdAt;

  ExamScheduleModel({
    this.id,
    required this.classId,
    required this.subject,
    required this.examDate,
    required this.startTime,
    required this.endTime,
    this.room,
    this.notes,
    required this.createdAt,
  });

  factory ExamScheduleModel.fromMap(Map<String, dynamic> map) {
    return ExamScheduleModel(
      id: map['id'] as int?,
      classId: map['class_id'] as int,
      subject: map['subject'] as String,
      examDate: DateTime.parse(map['exam_date'] as String),
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      room: map['room'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'subject': subject,
      'exam_date': examDate.toIso8601String().split('T')[0],
      'start_time': startTime,
      'end_time': endTime,
      'room': room,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}