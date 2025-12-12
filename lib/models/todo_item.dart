class TodoItem {
  int? id;
  String title;
  String description;
  String category;
  bool isDone;
  bool isPriority;
  DateTime createdAt;
  DateTime? dueDate;
  DateTime? completedAt;

  TodoItem({
    this.id,
    required this.title,
    this.description = '',
    this.category = 'Personnel',
    this.isDone = false,
    this.isPriority = false,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'isDone': isDone ? 1 : 0,
      'isPriority': isPriority ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      category: json['category'] ?? 'Personnel',
      isDone: json['isDone'] == 1,
      isPriority: json['isPriority'] == 1,
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    );
  }
}
