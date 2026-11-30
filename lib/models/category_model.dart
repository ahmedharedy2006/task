// ============================================================================
// Model: CategoryModel
// Purpose: Represents a task category (e.g., Work, Study, Personal, Health).
// Storage: Saved inside Hive 'categories_box' using 4 CRUD operations.
// ============================================================================

class CategoryModel {
  // Unique identifier for the category
  final String id;

  // Name of the category (e.g., "Work", "College", "Personal")
  final String name;

  // Optional description providing additional details about the category
  final String description;

  // Constructor with required id, name, and optional description
  CategoryModel({
    required this.id,
    required this.name,
    this.description = '',
  });

  // Convert CategoryModel to a Map to save into Hive Box (Create & Update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  // Create CategoryModel from a Map retrieved from Hive Box (Read)
  factory CategoryModel.fromMap(Map<dynamic, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
    );
  }
}
