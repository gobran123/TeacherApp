// نماذج بيانات المدرسة والمواد والفصول

class SubjectModel {
  final String? id;
  final String name;
  final String nameEn;
  final String code;
  final String? description;
  final String? iconPath;
  final String? color;
  final bool isActive;
  final int order;
  final DateTime createdAt;

  SubjectModel({
    this.id,
    required this.name,
    required this.nameEn,
    required this.code,
    this.description,
    this.iconPath,
    this.color,
    this.isActive = true,
    this.order = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_en': nameEn,
      'code': code,
      'description': description,
      'icon_path': iconPath,
      'color': color,
      'is_active': isActive,
      'order': order,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      nameEn: map['name_en'] ?? '',
      code: map['code'] ?? '',
      description: map['description'],
      iconPath: map['icon_path'],
      color: map['color'],
      isActive: map['is_active'] ?? true,
      order: map['order'] ?? 0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  SubjectModel copyWith({
    String? id,
    String? name,
    String? nameEn,
    String? code,
    String? description,
    String? iconPath,
    String? color,
    bool? isActive,
    int? order,
    DateTime? createdAt,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      code: code ?? this.code,
      description: description ?? this.description,
      iconPath: iconPath ?? this.iconPath,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class EnhancedClassModel {
  final String? id;
  final String name;
  final String nameEn;
  final String stage; // المرحلة
  final String grade; // الصف
  final String section; // الشعبة
  final String? description;
  final int capacity;
  final int currentStudents;
  final String? roomNumber;
  final String? teacherId; // معلم الفصل الرئيسي
  final bool isActive;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  EnhancedClassModel({
    this.id,
    required this.name,
    required this.nameEn,
    required this.stage,
    required this.grade,
    required this.section,
    this.description,
    this.capacity = 30,
    this.currentStudents = 0,
    this.roomNumber,
    this.teacherId,
    this.isActive = true,
    this.metadata = const {},
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_en': nameEn,
      'stage': stage,
      'grade': grade,
      'section': section,
      'description': description,
      'capacity': capacity,
      'current_students': currentStudents,
      'room_number': roomNumber,
      'teacher_id': teacherId,
      'is_active': isActive,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory EnhancedClassModel.fromMap(Map<String, dynamic> map) {
    return EnhancedClassModel(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      nameEn: map['name_en'] ?? '',
      stage: map['stage'] ?? '',
      grade: map['grade'] ?? '',
      section: map['section'] ?? '',
      description: map['description'],
      capacity: map['capacity'] ?? 30,
      currentStudents: map['current_students'] ?? 0,
      roomNumber: map['room_number'],
      teacherId: map['teacher_id'],
      isActive: map['is_active'] ?? true,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  EnhancedClassModel copyWith({
    String? id,
    String? name,
    String? nameEn,
    String? stage,
    String? grade,
    String? section,
    String? description,
    int? capacity,
    int? currentStudents,
    String? roomNumber,
    String? teacherId,
    bool? isActive,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return EnhancedClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      stage: stage ?? this.stage,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      description: description ?? this.description,
      capacity: capacity ?? this.capacity,
      currentStudents: currentStudents ?? this.currentStudents,
      roomNumber: roomNumber ?? this.roomNumber,
      teacherId: teacherId ?? this.teacherId,
      isActive: isActive ?? this.isActive,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // الحصول على اسم الفصل الكامل
  String get fullName => '$stage - $grade - الشعبة $section';
  
  // حساب نسبة الإشغال
  double get occupancyRate => capacity > 0 ? (currentStudents / capacity) * 100 : 0;
  
  // التحقق من إمكانية إضافة طلاب جدد
  bool get canAddStudents => currentStudents < capacity;
  
  // عدد المقاعد المتاحة
  int get availableSeats => capacity - currentStudents;
}

class ScheduleItemModel {
  final String? id;
  final String classId;
  final String subjectId;
  final String teacherId;
  final DayOfWeek dayOfWeek;
  final int period; // الحصة (1-8)
  final String startTime;
  final String endTime;
  final String? roomNumber;
  final ScheduleType type;
  final bool isActive;
  final DateTime createdAt;

  ScheduleItemModel({
    this.id,
    required this.classId,
    required this.subjectId,
    required this.teacherId,
    required this.dayOfWeek,
    required this.period,
    required this.startTime,
    required this.endTime,
    this.roomNumber,
    this.type = ScheduleType.regular,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'subject_id': subjectId,
      'teacher_id': teacherId,
      'day_of_week': dayOfWeek.index,
      'period': period,
      'start_time': startTime,
      'end_time': endTime,
      'room_number': roomNumber,
      'type': type.name,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ScheduleItemModel.fromMap(Map<String, dynamic> map) {
    return ScheduleItemModel(
      id: map['id']?.toString(),
      classId: map['class_id'] ?? '',
      subjectId: map['subject_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      dayOfWeek: DayOfWeek.values[map['day_of_week'] ?? 0],
      period: map['period'] ?? 1,
      startTime: map['start_time'] ?? '',
      endTime: map['end_time'] ?? '',
      roomNumber: map['room_number'],
      type: ScheduleType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ScheduleType.regular,
      ),
      isActive: map['is_active'] ?? true,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  ScheduleItemModel copyWith({
    String? id,
    String? classId,
    String? subjectId,
    String? teacherId,
    DayOfWeek? dayOfWeek,
    int? period,
    String? startTime,
    String? endTime,
    String? roomNumber,
    ScheduleType? type,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ScheduleItemModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      subjectId: subjectId ?? this.subjectId,
      teacherId: teacherId ?? this.teacherId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      period: period ?? this.period,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      roomNumber: roomNumber ?? this.roomNumber,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // الحصول على اسم اليوم بالعربية
  String get dayNameAr {
    switch (dayOfWeek) {
      case DayOfWeek.saturday:
        return 'السبت';
      case DayOfWeek.sunday:
        return 'الأحد';
      case DayOfWeek.monday:
        return 'الاثنين';
      case DayOfWeek.tuesday:
        return 'الثلاثاء';
      case DayOfWeek.wednesday:
        return 'الأربعاء';
      case DayOfWeek.thursday:
        return 'الخميس';
      case DayOfWeek.friday:
        return 'الجمعة';
    }
  }
}

enum DayOfWeek {
  saturday,   // 0
  sunday,     // 1
  monday,     // 2
  tuesday,    // 3
  wednesday,  // 4
  thursday,   // 5
  friday,     // 6
}

enum ScheduleType {
  regular,    // حصة عادية
  exam,       // امتحان
  break_time, // استراحة
  activity,   // نشاط
  meeting,    // اجتماع
}

class TeacherSubjectAssignmentModel {
  final String? id;
  final String teacherId;
  final String subjectId;
  final String classId;
  final int weeklyHours;
  final bool isPrimary; // هل هو المعلم الأساسي للمادة
  final String? notes;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime createdAt;

  TeacherSubjectAssignmentModel({
    this.id,
    required this.teacherId,
    required this.subjectId,
    required this.classId,
    this.weeklyHours = 1,
    this.isPrimary = false,
    this.notes,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'subject_id': subjectId,
      'class_id': classId,
      'weekly_hours': weeklyHours,
      'is_primary': isPrimary,
      'notes': notes,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TeacherSubjectAssignmentModel.fromMap(Map<String, dynamic> map) {
    return TeacherSubjectAssignmentModel(
      id: map['id']?.toString(),
      teacherId: map['teacher_id'] ?? '',
      subjectId: map['subject_id'] ?? '',
      classId: map['class_id'] ?? '',
      weeklyHours: map['weekly_hours'] ?? 1,
      isPrimary: map['is_primary'] ?? false,
      notes: map['notes'],
      startDate: DateTime.parse(map['start_date']),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date']) : null,
      isActive: map['is_active'] ?? true,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class SchoolYearModel {
  final String? id;
  final String name;
  final String nameEn;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCurrent;
  final List<SemesterModel> semesters;
  final Map<String, dynamic> settings;
  final DateTime createdAt;

  SchoolYearModel({
    this.id,
    required this.name,
    required this.nameEn,
    required this.startDate,
    required this.endDate,
    this.isCurrent = false,
    this.semesters = const [],
    this.settings = const {},
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_en': nameEn,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'is_current': isCurrent,
      'semesters': semesters.map((s) => s.toMap()).toList(),
      'settings': settings,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SchoolYearModel.fromMap(Map<String, dynamic> map) {
    return SchoolYearModel(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      nameEn: map['name_en'] ?? '',
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      isCurrent: map['is_current'] ?? false,
      semesters: List<SemesterModel>.from(
        map['semesters']?.map((x) => SemesterModel.fromMap(x)) ?? [],
      ),
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class SemesterModel {
  final String? id;
  final String schoolYearId;
  final String name;
  final String nameEn;
  final int number; // 1, 2, 3
  final DateTime startDate;
  final DateTime endDate;
  final bool isCurrent;
  final DateTime createdAt;

  SemesterModel({
    this.id,
    required this.schoolYearId,
    required this.name,
    required this.nameEn,
    required this.number,
    required this.startDate,
    required this.endDate,
    this.isCurrent = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'school_year_id': schoolYearId,
      'name': name,
      'name_en': nameEn,
      'number': number,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'is_current': isCurrent,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SemesterModel.fromMap(Map<String, dynamic> map) {
    return SemesterModel(
      id: map['id']?.toString(),
      schoolYearId: map['school_year_id'] ?? '',
      name: map['name'] ?? '',
      nameEn: map['name_en'] ?? '',
      number: map['number'] ?? 1,
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      isCurrent: map['is_current'] ?? false,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}