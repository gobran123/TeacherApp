class EnhancedBehaviorModel {
  final String? id;
  final String studentId;
  final String teacherId;
  final String classId;
  final String behaviorType;
  final BehaviorCategory category;
  final String description;
  final int points;
  final DateTime date;
  final String? notes;
  final List<String> attachments;
  final BehaviorStatus status;
  final String? parentResponse;
  final DateTime? parentResponseDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  EnhancedBehaviorModel({
    this.id,
    required this.studentId,
    required this.teacherId,
    required this.classId,
    required this.behaviorType,
    required this.category,
    required this.description,
    required this.points,
    required this.date,
    this.notes,
    this.attachments = const [],
    this.status = BehaviorStatus.active,
    this.parentResponse,
    this.parentResponseDate,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'teacher_id': teacherId,
      'class_id': classId,
      'behavior_type': behaviorType,
      'category': category.name,
      'description': description,
      'points': points,
      'date': date.toIso8601String().split('T')[0],
      'notes': notes,
      'attachments': attachments,
      'status': status.name,
      'parent_response': parentResponse,
      'parent_response_date': parentResponseDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory EnhancedBehaviorModel.fromMap(Map<String, dynamic> map) {
    return EnhancedBehaviorModel(
      id: map['id']?.toString(),
      studentId: map['student_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      classId: map['class_id'] ?? '',
      behaviorType: map['behavior_type'] ?? '',
      category: BehaviorCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => BehaviorCategory.neutral,
      ),
      description: map['description'] ?? '',
      points: map['points'] ?? 0,
      date: DateTime.parse(map['date']),
      notes: map['notes'],
      attachments: List<String>.from(map['attachments'] ?? []),
      status: BehaviorStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BehaviorStatus.active,
      ),
      parentResponse: map['parent_response'],
      parentResponseDate: map['parent_response_date'] != null 
          ? DateTime.parse(map['parent_response_date']) 
          : null,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
    );
  }

  EnhancedBehaviorModel copyWith({
    String? id,
    String? studentId,
    String? teacherId,
    String? classId,
    String? behaviorType,
    BehaviorCategory? category,
    String? description,
    int? points,
    DateTime? date,
    String? notes,
    List<String>? attachments,
    BehaviorStatus? status,
    String? parentResponse,
    DateTime? parentResponseDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EnhancedBehaviorModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      teacherId: teacherId ?? this.teacherId,
      classId: classId ?? this.classId,
      behaviorType: behaviorType ?? this.behaviorType,
      category: category ?? this.category,
      description: description ?? this.description,
      points: points ?? this.points,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      parentResponse: parentResponse ?? this.parentResponse,
      parentResponseDate: parentResponseDate ?? this.parentResponseDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum BehaviorCategory {
  positive,    // إيجابي
  negative,    // سلبي
  neutral,     // محايد
}

enum BehaviorStatus {
  active,      // نشط
  resolved,    // تم حله
  pending,     // في انتظار المراجعة
  acknowledged, // تم الاعتراف به
}

class BehaviorTypeModel {
  final String? id;
  final String name;
  final String description;
  final BehaviorCategory category;
  final int points;
  final bool isActive;
  final DateTime createdAt;

  BehaviorTypeModel({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.points,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category.name,
      'points': points,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory BehaviorTypeModel.fromMap(Map<String, dynamic> map) {
    return BehaviorTypeModel(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: BehaviorCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => BehaviorCategory.neutral,
      ),
      points: map['points'] ?? 0,
      isActive: map['is_active'] ?? true,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class StudentBehaviorStatsModel {
  final String studentId;
  final int totalPositivePoints;
  final int totalNegativePoints;
  final int netPoints;
  final int positiveCount;
  final int negativeCount;
  final Map<String, int> behaviorTypeStats;
  final List<EnhancedBehaviorModel> recentBehaviors;

  StudentBehaviorStatsModel({
    required this.studentId,
    required this.totalPositivePoints,
    required this.totalNegativePoints,
    required this.netPoints,
    required this.positiveCount,
    required this.negativeCount,
    this.behaviorTypeStats = const {},
    this.recentBehaviors = const [],
  });

  factory StudentBehaviorStatsModel.fromBehaviorList(
    String studentId,
    List<EnhancedBehaviorModel> behaviors,
  ) {
    int positivePoints = behaviors
        .where((b) => b.category == BehaviorCategory.positive)
        .fold(0, (sum, b) => sum + b.points);
    
    int negativePoints = behaviors
        .where((b) => b.category == BehaviorCategory.negative)
        .fold(0, (sum, b) => sum + b.points);
    
    int positiveCount = behaviors
        .where((b) => b.category == BehaviorCategory.positive)
        .length;
    
    int negativeCount = behaviors
        .where((b) => b.category == BehaviorCategory.negative)
        .length;

    return StudentBehaviorStatsModel(
      studentId: studentId,
      totalPositivePoints: positivePoints,
      totalNegativePoints: negativePoints,
      netPoints: positivePoints - negativePoints,
      positiveCount: positiveCount,
      negativeCount: negativeCount,
      recentBehaviors: behaviors.take(10).toList(),
    );
  }
}

class CommitmentModel {
  final String? id;
  final String studentId;
  final String teacherId;
  final String title;
  final String description;
  final List<String> commitments;
  final DateTime startDate;
  final DateTime endDate;
  final CommitmentStatus status;
  final String? parentSignature;
  final DateTime? parentSignedAt;
  final String? teacherNotes;
  final DateTime createdAt;

  CommitmentModel({
    this.id,
    required this.studentId,
    required this.teacherId,
    required this.title,
    required this.description,
    required this.commitments,
    required this.startDate,
    required this.endDate,
    this.status = CommitmentStatus.active,
    this.parentSignature,
    this.parentSignedAt,
    this.teacherNotes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'teacher_id': teacherId,
      'title': title,
      'description': description,
      'commitments': commitments,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'status': status.name,
      'parent_signature': parentSignature,
      'parent_signed_at': parentSignedAt?.toIso8601String(),
      'teacher_notes': teacherNotes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CommitmentModel.fromMap(Map<String, dynamic> map) {
    return CommitmentModel(
      id: map['id']?.toString(),
      studentId: map['student_id'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      commitments: List<String>.from(map['commitments'] ?? []),
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      status: CommitmentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => CommitmentStatus.active,
      ),
      parentSignature: map['parent_signature'],
      parentSignedAt: map['parent_signed_at'] != null 
          ? DateTime.parse(map['parent_signed_at']) 
          : null,
      teacherNotes: map['teacher_notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

enum CommitmentStatus {
  active,      // نشط
  completed,   // مكتمل
  violated,    // تم خرقه
  cancelled,   // ملغي
}