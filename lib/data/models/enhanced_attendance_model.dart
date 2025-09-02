class EnhancedAttendanceModel {
  final String? id;
  final String studentId;
  final String classId;
  final String teacherId;
  final DateTime date;
  final AttendanceStatus status;
  final String? lateReason;
  final int? lateMinutes;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? excuseId; // مرتبط بعذر الغياب

  EnhancedAttendanceModel({
    this.id,
    required this.studentId,
    required this.classId,
    required this.teacherId,
    required this.date,
    required this.status,
    this.lateReason,
    this.lateMinutes,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.excuseId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'teacher_id': teacherId,
      'date': date.toIso8601String().split('T')[0], // تاريخ فقط
      'status': status.name,
      'late_reason': lateReason,
      'late_minutes': lateMinutes,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'excuse_id': excuseId,
    };
  }

  factory EnhancedAttendanceModel.fromMap(Map<String, dynamic> map) {
    return EnhancedAttendanceModel(
      id: map['id']?.toString(),
      studentId: map['student_id'] ?? '',
      classId: map['class_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      date: DateTime.parse(map['date']),
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AttendanceStatus.absent,
      ),
      lateReason: map['late_reason'],
      lateMinutes: map['late_minutes'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      excuseId: map['excuse_id'],
    );
  }

  EnhancedAttendanceModel copyWith({
    String? id,
    String? studentId,
    String? classId,
    String? teacherId,
    DateTime? date,
    AttendanceStatus? status,
    String? lateReason,
    int? lateMinutes,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? excuseId,
  }) {
    return EnhancedAttendanceModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      teacherId: teacherId ?? this.teacherId,
      date: date ?? this.date,
      status: status ?? this.status,
      lateReason: lateReason ?? this.lateReason,
      lateMinutes: lateMinutes ?? this.lateMinutes,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      excuseId: excuseId ?? this.excuseId,
    );
  }
}

enum AttendanceStatus {
  present,    // حاضر
  absent,     // غائب
  late,       // متأخر
  excused,    // غياب بعذر
}

class ExcuseModel {
  final String? id;
  final String studentId;
  final String parentId;
  final String teacherId;
  final DateTime date;
  final String reason;
  final String? description;
  final List<String> attachments;
  final ExcuseStatus status;
  final String? teacherResponse;
  final DateTime? responseDate;
  final DateTime createdAt;

  ExcuseModel({
    this.id,
    required this.studentId,
    required this.parentId,
    required this.teacherId,
    required this.date,
    required this.reason,
    this.description,
    this.attachments = const [],
    this.status = ExcuseStatus.pending,
    this.teacherResponse,
    this.responseDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'parent_id': parentId,
      'teacher_id': teacherId,
      'date': date.toIso8601String().split('T')[0],
      'reason': reason,
      'description': description,
      'attachments': attachments,
      'status': status.name,
      'teacher_response': teacherResponse,
      'response_date': responseDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ExcuseModel.fromMap(Map<String, dynamic> map) {
    return ExcuseModel(
      id: map['id']?.toString(),
      studentId: map['student_id'] ?? '',
      parentId: map['parent_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      date: DateTime.parse(map['date']),
      reason: map['reason'] ?? '',
      description: map['description'],
      attachments: List<String>.from(map['attachments'] ?? []),
      status: ExcuseStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ExcuseStatus.pending,
      ),
      teacherResponse: map['teacher_response'],
      responseDate: map['response_date'] != null 
          ? DateTime.parse(map['response_date']) 
          : null,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  ExcuseModel copyWith({
    String? id,
    String? studentId,
    String? parentId,
    String? teacherId,
    DateTime? date,
    String? reason,
    String? description,
    List<String>? attachments,
    ExcuseStatus? status,
    String? teacherResponse,
    DateTime? responseDate,
    DateTime? createdAt,
  }) {
    return ExcuseModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      parentId: parentId ?? this.parentId,
      teacherId: teacherId ?? this.teacherId,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      description: description ?? this.description,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      teacherResponse: teacherResponse ?? this.teacherResponse,
      responseDate: responseDate ?? this.responseDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum ExcuseStatus {
  pending,    // في انتظار المراجعة
  approved,   // موافق عليه
  rejected,   // مرفوض
}

class AttendanceStatsModel {
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final int excusedDays;
  final double attendanceRate;
  final Map<String, int> monthlyStats;

  AttendanceStatsModel({
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.lateDays,
    required this.excusedDays,
    required this.attendanceRate,
    this.monthlyStats = const {},
  });

  factory AttendanceStatsModel.fromAttendanceList(
    List<EnhancedAttendanceModel> attendanceList,
  ) {
    int present = attendanceList
        .where((a) => a.status == AttendanceStatus.present)
        .length;
    int absent = attendanceList
        .where((a) => a.status == AttendanceStatus.absent)
        .length;
    int late = attendanceList
        .where((a) => a.status == AttendanceStatus.late)
        .length;
    int excused = attendanceList
        .where((a) => a.status == AttendanceStatus.excused)
        .length;
    
    int total = attendanceList.length;
    double rate = total > 0 ? (present + late + excused) / total * 100 : 0;

    return AttendanceStatsModel(
      totalDays: total,
      presentDays: present,
      absentDays: absent,
      lateDays: late,
      excusedDays: excused,
      attendanceRate: rate,
    );
  }
}