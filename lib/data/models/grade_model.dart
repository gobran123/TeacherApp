enum GradeType {
  monthly, // شهرية
  semester, // فصلية
  final_semester // المحصلة الفصلية
}

enum SemesterType {
  first, // الفصل الأول
  second // الفصل الثاني
}

class GradeModel {
  final int? id;
  final int studentId;
  final int classId;
  final String subject;
  final String? subjectCode; // رمز المادة
  final double grade;
  final double maxGrade;
  // final GradeType gradeType; // نوع الدرجة
  // final SemesterType semesterType; // نوع الفصل
  final bool isAbsent; // غائب
  final String? secretNumber; // الرقم السري
  final String? notes;
  final DateTime gradeDate;
  final DateTime createdAt;

  GradeModel({
    this.id,
    required this.studentId,
    required this.classId,
    required this.subject,
    required this.subjectCode,
    required this.grade,
    this.maxGrade = 100.0,
    // required this.gradeType,
    // required this.semesterType,
    this.isAbsent = false,
    this.secretNumber,
    this.notes,
    required this.gradeDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'subject': subject,
      'subject_code': subjectCode,
      'grade': grade,
      'max_grade': maxGrade,
      // 'grade_type': gradeType.toString().split('.').last,
      // 'semester_type': semesterType.toString().split('.').last,
      'is_absent': isAbsent,
      'secret_number': secretNumber,
      'notes': notes,
      'grade_date': gradeDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory GradeModel.fromMap(Map<String, dynamic> map) {
    return GradeModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      classId: map['class_id'] ?? 0,
      subject: map['subject'] ?? '',
      subjectCode: map['subject_code'] ?? '',
      grade: (map['grade'] ?? 0).toDouble(),
      maxGrade: (map['max_grade'] ?? 100).toDouble(),
      // gradeType: GradeType.values.firstWhere(
      //   (e) => e.toString().split('.').last == map['grade_type'],
      //   orElse: () => GradeType.monthly, 
      // ),
      // semesterType: SemesterType.values.firstWhere(
      //   (e) => e.toString().split('.').last == map['semester_type'],
      //   orElse: () => SemesterType.first, 
      // ),
      isAbsent: map['is_absent'] ?? false,
      secretNumber: map['secret_number'],
      notes: map['notes'],
      gradeDate: DateTime.parse(map['grade_date']),
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  double get percentage => (grade / maxGrade) * 100;
}