class AssignmentModel {
  final int? id;
  final String title;
  final String? description;
  final int classId;
  final DateTime dueDate;
  final DateTime createdAt;

  AssignmentModel({
    this.id,
    required this.title,
    this.description,
    required this.classId,
    required this.dueDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'class_id': classId,
      'due_date': dueDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AssignmentModel.fromMap(Map<String, dynamic> map) {
    return AssignmentModel(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'],
      classId: map['class_id'] ?? 0,
      dueDate: DateTime.parse(map['due_date']),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}