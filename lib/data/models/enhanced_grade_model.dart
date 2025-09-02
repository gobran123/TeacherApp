class EnhancedGradeModel {
  final String? id;
  final String studentId;
  final String subjectId;
  final String classId;
  final String teacherId;
  final String examId;
  final GradeType type;
  final double marks;
  final double totalMarks;
  final double percentage;
  final String? grade;
  final GradeStatus status;
  final DateTime examDate;
  final String? notes;
  final bool isAbsent;
  final DateTime createdAt;
  final DateTime? updatedAt;

  EnhancedGradeModel({
    this.id,
    required this.studentId,
    required this.subjectId,
    required this.classId,
    required this.teacherId,
    required this.examId,
    required this.type,
    required this.marks,
    required this.totalMarks,
    required this.percentage,
    this.grade,
    this.status = GradeStatus.active,
    required this.examDate,
    this.notes,
    this.isAbsent = false,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'subject_id': subjectId,
      'class_id': classId,
      'teacher_id': teacherId,
      'exam_id': examId,
      'type': type.name,
      'marks': marks,
      'total_marks': totalMarks,
      'percentage': percentage,
      'grade': grade,
      'status': status.name,
      'exam_date': examDate.toIso8601String().split('T')[0],
      'notes': notes,
      'is_absent': isAbsent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory EnhancedGradeModel.fromMap(Map<String, dynamic> map) {
    double marks = (map['marks'] ?? 0).toDouble();
    double totalMarks = (map['total_marks'] ?? 100).toDouble();
    double percentage = totalMarks > 0 ? (marks / totalMarks) * 100 : 0;
    
    return EnhancedGradeModel(
      id: map['id']?.toString(),
      studentId: map['student_id'] ?? '',
      subjectId: map['subject_id'] ?? '',
      classId: map['class_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      examId: map['exam_id'] ?? '',
      type: GradeType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => GradeType.monthly,
      ),
      marks: marks,
      totalMarks: totalMarks,
      percentage: percentage,
      grade: map['grade'],
      status: GradeStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => GradeStatus.active,
      ),
      examDate: DateTime.parse(map['exam_date']),
      notes: map['notes'],
      isAbsent: map['is_absent'] ?? false,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }

  EnhancedGradeModel copyWith({
    String? id,
    String? studentId,
    String? subjectId,
    String? classId,
    String? teacherId,
    String? examId,
    GradeType? type,
    double? marks,
    double? totalMarks,
    double? percentage,
    String? grade,
    GradeStatus? status,
    DateTime? examDate,
    String? notes,
    bool? isAbsent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EnhancedGradeModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      subjectId: subjectId ?? this.subjectId,
      classId: classId ?? this.classId,
      teacherId: teacherId ?? this.teacherId,
      examId: examId ?? this.examId,
      type: type ?? this.type,
      marks: marks ?? this.marks,
      totalMarks: totalMarks ?? this.totalMarks,
      percentage: percentage ?? this.percentage,
      grade: grade ?? this.grade,
      status: status ?? this.status,
      examDate: examDate ?? this.examDate,
      notes: notes ?? this.notes,
      isAbsent: isAbsent ?? this.isAbsent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // حساب الدرجة الحرفية
  String getLetterGrade() {
    if (isAbsent) return 'غائب';
    
    if (percentage >= 90) return 'ممتاز';
    if (percentage >= 80) return 'جيد جداً';
    if (percentage >= 70) return 'جيد';
    if (percentage >= 60) return 'مقبول';
    return 'ضعيف';
  }

  // تحديد لون الدرجة
  String getGradeColor() {
    if (isAbsent) return 'grey';
    
    if (percentage >= 90) return 'green';
    if (percentage >= 80) return 'blue';
    if (percentage >= 70) return 'orange';
    if (percentage >= 60) return 'yellow';
    return 'red';
  }
}

enum GradeType {
  monthly,      // شهرية
  midterm,      // نصف فصلية
  final_exam,   // نهائية
  quiz,         // اختبار قصير
  assignment,   // واجب
  project,      // مشروع
  oral,         // شفهي
  practical,    // عملي
}

enum GradeStatus {
  active,       // نشط
  archived,     // مؤرشف
  cancelled,    // ملغي
  pending,      // في انتظار المراجعة
}

class ExamModel {
  final String? id;
  final String name;
  final String subjectId;
  final String classId;
  final String teacherId;
  final GradeType type;
  final DateTime date;
  final double totalMarks;
  final int duration; // بالدقائق
  final String? instructions;
  final ExamStatus status;
  final DateTime createdAt;

  ExamModel({
    this.id,
    required this.name,
    required this.subjectId,
    required this.classId,
    required this.teacherId,
    required this.type,
    required this.date,
    required this.totalMarks,
    this.duration = 60,
    this.instructions,
    this.status = ExamStatus.scheduled,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subject_id': subjectId,
      'class_id': classId,
      'teacher_id': teacherId,
      'type': type.name,
      'date': date.toIso8601String(),
      'total_marks': totalMarks,
      'duration': duration,
      'instructions': instructions,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ExamModel.fromMap(Map<String, dynamic> map) {
    return ExamModel(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      subjectId: map['subject_id'] ?? '',
      classId: map['class_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      type: GradeType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => GradeType.monthly,
      ),
      date: DateTime.parse(map['date']),
      totalMarks: (map['total_marks'] ?? 100).toDouble(),
      duration: map['duration'] ?? 60,
      instructions: map['instructions'],
      status: ExamStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ExamStatus.scheduled,
      ),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

enum ExamStatus {
  scheduled,    // مجدول
  ongoing,      // جاري
  completed,    // مكتمل
  cancelled,    // ملغي
  postponed,    // مؤجل
}

class StudentGradeStatsModel {
  final String studentId;
  final String subjectId;
  final double averageGrade;
  final double totalMarks;
  final double obtainedMarks;
  final List<EnhancedGradeModel> grades;
  final Map<GradeType, double> gradesByType;
  final String overallGrade;
  final int rank; // ترتيب الطالب

  StudentGradeStatsModel({
    required this.studentId,
    required this.subjectId,
    required this.averageGrade,
    required this.totalMarks,
    required this.obtainedMarks,
    required this.grades,
    this.gradesByType = const {},
    required this.overallGrade,
    this.rank = 0,
  });

  factory StudentGradeStatsModel.fromGradeList(
    String studentId,
    String subjectId,
    List<EnhancedGradeModel> grades,
  ) {
    if (grades.isEmpty) {
      return StudentGradeStatsModel(
        studentId: studentId,
        subjectId: subjectId,
        averageGrade: 0,
        totalMarks: 0,
        obtainedMarks: 0,
        grades: [],
        overallGrade: 'غير محدد',
      );
    }

    double totalObtained = grades.fold(0, (sum, grade) => sum + grade.marks);
    double totalPossible = grades.fold(0, (sum, grade) => sum + grade.totalMarks);
    double average = totalPossible > 0 ? (totalObtained / totalPossible) * 100 : 0;

    String overallGrade = _calculateOverallGrade(average);

    return StudentGradeStatsModel(
      studentId: studentId,
      subjectId: subjectId,
      averageGrade: average,
      totalMarks: totalPossible,
      obtainedMarks: totalObtained,
      grades: grades,
      overallGrade: overallGrade,
    );
  }

  static String _calculateOverallGrade(double percentage) {
    if (percentage >= 90) return 'ممتاز';
    if (percentage >= 80) return 'جيد جداً';
    if (percentage >= 70) return 'جيد';
    if (percentage >= 60) return 'مقبول';
    return 'ضعيف';
  }
}

class ClassGradeStatsModel {
  final String classId;
  final String subjectId;
  final double classAverage;
  final double highestGrade;
  final double lowestGrade;
  final int totalStudents;
  final int passedStudents;
  final int failedStudents;
  final Map<String, int> gradeDistribution;

  ClassGradeStatsModel({
    required this.classId,
    required this.subjectId,
    required this.classAverage,
    required this.highestGrade,
    required this.lowestGrade,
    required this.totalStudents,
    required this.passedStudents,
    required this.failedStudents,
    this.gradeDistribution = const {},
  });

  factory ClassGradeStatsModel.fromGradeList(
    String classId,
    String subjectId,
    List<EnhancedGradeModel> grades,
  ) {
    if (grades.isEmpty) {
      return ClassGradeStatsModel(
        classId: classId,
        subjectId: subjectId,
        classAverage: 0,
        highestGrade: 0,
        lowestGrade: 0,
        totalStudents: 0,
        passedStudents: 0,
        failedStudents: 0,
      );
    }

    List<double> percentages = grades.map((g) => g.percentage).toList();
    double average = percentages.reduce((a, b) => a + b) / percentages.length;
    double highest = percentages.reduce((a, b) => a > b ? a : b);
    double lowest = percentages.reduce((a, b) => a < b ? a : b);
    
    int passed = percentages.where((p) => p >= 60).length;
    int failed = percentages.where((p) => p < 60).length;

    return ClassGradeStatsModel(
      classId: classId,
      subjectId: subjectId,
      classAverage: average,
      highestGrade: highest,
      lowestGrade: lowest,
      totalStudents: grades.length,
      passedStudents: passed,
      failedStudents: failed,
    );
  }
}