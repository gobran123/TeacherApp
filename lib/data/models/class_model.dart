class ClassModel {
  final int? id;
  final String name;
  final String stage;
  final int studentsCount;
  final String? description;
  final DateTime createdAt;

  ClassModel({
    this.id,
    required this.name,
    required this.stage,
    required this.studentsCount,
    this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'stage': stage,
      'students_count': studentsCount,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map['id'],
      name: map['name'] ?? '',
      stage: map['stage'] ?? '',
      studentsCount: map['students_count'] ?? 0,
      description: map['description'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}