// ============================================================================
// Model: TaskModel
// Purpose: Represents an individual to-do task item in the application.
// Storage: Saved inside Hive 'tasks_box' using 4 CRUD operations.
// ============================================================================

class TaskModel {
  // Unique task ID generated via timestamp
  final String id;

  // Title / summary of the task
  final String title;

  // Detailed description or notes for the task
  final String description;

  // Category this task belongs to (e.g., "Work", "Study", "Personal")
  final String categoryName;

  // Completion status: true if task is done, false if pending
  final bool isCompleted;

  // Constructor with required and optional parameters
  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.categoryName,
    this.isCompleted = false,
  });

  // Convert TaskModel to a Map for Hive box persistence (Create & Update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'categoryName': categoryName,
      'isCompleted': isCompleted,
    };
  }

  // Create TaskModel from a Map retrieved from Hive (Read)
  factory TaskModel.fromMap(Map<dynamic, dynamic> map) {
    return TaskModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      categoryName: map['categoryName']?.toString() ?? 'General',
      isCompleted: map['isCompleted'] == true,
    );
  }

  // CopyWith helper method to easily update specific task properties (e.g., toggling completion)
  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryName,
    bool? isCompleted,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryName: categoryName ?? this.categoryName,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
