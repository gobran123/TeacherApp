class EnhancedAssignmentModel {
  final String? id;
  final String title;
  final String? description;
  final String subjectId;
  final String classId;
  final String teacherId;
  final DateTime dueDate;
  final AssignmentType type;
  final List<String> attachments;
  final bool hasAttachments;
  final int totalMarks;
  final List<String> instructions;
  final AssignmentStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool allowLateSubmission;
  final DateTime? lateSubmissionDeadline;

  EnhancedAssignmentModel({
    this.id,
    required this.title,
    this.description,
    required this.subjectId,
    required this.classId,
    required this.teacherId,
    required this.dueDate,
    this.type = AssignmentType.homework,
    this.attachments = const [],
    this.hasAttachments = false,
    this.totalMarks = 100,
    this.instructions = const [],
    this.status = AssignmentStatus.active,
    required this.createdAt,
    this.updatedAt,
    this.allowLateSubmission = false,
    this.lateSubmissionDeadline,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject_id': subjectId,
      'class_id': classId,
      'teacher_id': teacherId,
      'due_date': dueDate.toIso8601String(),
      'type': type.name,
      'attachments': attachments,
      'has_attachments': hasAttachments,
      'total_marks': totalMarks,
      'instructions': instructions,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'allow_late_submission': allowLateSubmission,
      'late_submission_deadline': lateSubmissionDeadline?.toIso8601String(),
    };
  }

  factory EnhancedAssignmentModel.fromMap(Map<String, dynamic> map) {
    return EnhancedAssignmentModel(
      id: map['id']?.toString(),
      title: map['title'] ?? '',
      description: map['description'],
      subjectId: map['subject_id'] ?? '',
      classId: map['class_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      dueDate: DateTime.parse(map['due_date']),
      type: AssignmentType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AssignmentType.homework,
      ),
      attachments: List<String>.from(map['attachments'] ?? []),
      hasAttachments: map['has_attachments'] ?? false,
      totalMarks: map['total_marks'] ?? 100,
      instructions: List<String>.from(map['instructions'] ?? []),
      status: AssignmentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AssignmentStatus.active,
      ),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      allowLateSubmission: map['allow_late_submission'] ?? false,
      lateSubmissionDeadline: map['late_submission_deadline'] != null 
          ? DateTime.parse(map['late_submission_deadline']) 
          : null,
    );
  }

  EnhancedAssignmentModel copyWith({
    String? id,
    String? title,
    String? description,
    String? subjectId,
    String? classId,
    String? teacherId,
    DateTime? dueDate,
    AssignmentType? type,
    List<String>? attachments,
    bool? hasAttachments,
    int? totalMarks,
    List<String>? instructions,
    AssignmentStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? allowLateSubmission,
    DateTime? lateSubmissionDeadline,
  }) {
    return EnhancedAssignmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subjectId: subjectId ?? this.subjectId,
      classId: classId ?? this.classId,
      teacherId: teacherId ?? this.teacherId,
      dueDate: dueDate ?? this.dueDate,
      type: type ?? this.type,
      attachments: attachments ?? this.attachments,
      hasAttachments: hasAttachments ?? this.hasAttachments,
      totalMarks: totalMarks ?? this.totalMarks,
      instructions: instructions ?? this.instructions,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      allowLateSubmission: allowLateSubmission ?? this.allowLateSubmission,
      lateSubmissionDeadline: lateSubmissionDeadline ?? this.lateSubmissionDeadline,
    );
  }
}

enum AssignmentType {
  homework,        // واجب منزلي
  classwork,       // عمل صفي
  project,         // مشروع
  research,        // بحث
  presentation,    // عرض تقديمي
  quiz,           // اختبار قصير
  exam,           // امتحان
}

enum AssignmentStatus {
  draft,          // مسودة
  active,         // نشط
  completed,      // مكتمل
  cancelled,      // ملغي
  expired,        // منتهي الصلاحية
}

class AssignmentSubmissionModel {
  final String? id;
  final String assignmentId;
  final String studentId;
  final String? content;
  final List<String> attachments;
  final DateTime submittedAt;
  final bool isLate;
  final SubmissionStatus status;
  final int? grade;
  final String? feedback;
  final DateTime? gradedAt;

  AssignmentSubmissionModel({
    this.id,
    required this.assignmentId,
    required this.studentId,
    this.content,
    this.attachments = const [],
    required this.submittedAt,
    this.isLate = false,
    this.status = SubmissionStatus.submitted,
    this.grade,
    this.feedback,
    this.gradedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'assignment_id': assignmentId,
      'student_id': studentId,
      'content': content,
      'attachments': attachments,
      'submitted_at': submittedAt.toIso8601String(),
      'is_late': isLate,
      'status': status.name,
      'grade': grade,
      'feedback': feedback,
      'graded_at': gradedAt?.toIso8601String(),
    };
  }

  factory AssignmentSubmissionModel.fromMap(Map<String, dynamic> map) {
    return AssignmentSubmissionModel(
      id: map['id']?.toString(),
      assignmentId: map['assignment_id'] ?? '',
      studentId: map['student_id'] ?? '',
      content: map['content'],
      attachments: List<String>.from(map['attachments'] ?? []),
      submittedAt: DateTime.parse(map['submitted_at']),
      isLate: map['is_late'] ?? false,
      status: SubmissionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SubmissionStatus.submitted,
      ),
      grade: map['grade'],
      feedback: map['feedback'],
      gradedAt: map['graded_at'] != null ? DateTime.parse(map['graded_at']) : null,
    );
  }

  AssignmentSubmissionModel copyWith({
    String? id,
    String? assignmentId,
    String? studentId,
    String? content,
    List<String>? attachments,
    DateTime? submittedAt,
    bool? isLate,
    SubmissionStatus? status,
    int? grade,
    String? feedback,
    DateTime? gradedAt,
  }) {
    return AssignmentSubmissionModel(
      id: id ?? this.id,
      assignmentId: assignmentId ?? this.assignmentId,
      studentId: studentId ?? this.studentId,
      content: content ?? this.content,
      attachments: attachments ?? this.attachments,
      submittedAt: submittedAt ?? this.submittedAt,
      isLate: isLate ?? this.isLate,
      status: status ?? this.status,
      grade: grade ?? this.grade,
      feedback: feedback ?? this.feedback,
      gradedAt: gradedAt ?? this.gradedAt,
    );
  }
}

enum SubmissionStatus {
  submitted,      // تم التسليم
  graded,         // تم التقييم
  returned,       // مُرجع للطالب
  missing,        // مفقود
}

class AssignmentStatsModel {
  final int totalSubmissions;
  final int gradedSubmissions;
  final int pendingSubmissions;
  final int lateSubmissions;
  final double averageGrade;
  final Map<String, int> gradeDistribution;

  AssignmentStatsModel({
    required this.totalSubmissions,
    required this.gradedSubmissions,
    required this.pendingSubmissions,
    required this.lateSubmissions,
    required this.averageGrade,
    this.gradeDistribution = const {},
  });

  factory AssignmentStatsModel.fromSubmissions(
    List<AssignmentSubmissionModel> submissions,
  ) {
    int total = submissions.length;
    int graded = submissions.where((s) => s.status == SubmissionStatus.graded).length;
    int pending = submissions.where((s) => s.status == SubmissionStatus.submitted).length;
    int late = submissions.where((s) => s.isLate).length;
    
    List<int> grades = submissions
        .where((s) => s.grade != null)
        .map((s) => s.grade!)
        .toList();
    
    double average = grades.isNotEmpty 
        ? grades.reduce((a, b) => a + b) / grades.length 
        : 0;

    return AssignmentStatsModel(
      totalSubmissions: total,
      gradedSubmissions: graded,
      pendingSubmissions: pending,
      lateSubmissions: late,
      averageGrade: average,
    );
  }
}