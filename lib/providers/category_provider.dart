// ============================================================================
// Provider: CategoryProvider
// Purpose: Handles all CRUD operations for Task Categories using Hive & Provider.
// 4 CRUD Operations:
//   1. CREATE (Add new category)
//   2. READ   (Get/load categories from Hive)
//   3. UPDATE (Edit existing category in Hive)
//   4. DELETE (Remove category from Hive)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/category_model.dart';
import '../services/hive_service.dart';

class CategoryProvider extends ChangeNotifier {
  // In-memory list of categories
  List<CategoryModel> _categories = [];

  // Loading state indicator
  bool _isLoading = false;

  // Constructor: Load categories automatically on creation
  CategoryProvider() {
    loadCategories();
  }

  // --------------------------------------------------------------------------
  // Getters
  // --------------------------------------------------------------------------
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  // --------------------------------------------------------------------------
  // [CRUD - READ]: Load all categories from Hive Box
  // --------------------------------------------------------------------------
  void loadCategories() {
    _isLoading = true;
    notifyListeners();

    try {
      final Box box = HiveService.getCategoriesBox();
      final List<CategoryModel> loadedList = [];

      for (var value in box.values) {
        if (value is Map) {
          loadedList.add(CategoryModel.fromMap(value));
        }
      }

      _categories = loadedList;
    } catch (e) {
      debugPrint('Error loading categories from Hive: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // [CRUD - CREATE]: Add new category to Hive Box
  // --------------------------------------------------------------------------
  Future<void> addCategory({
    required String name,
    required String description,
  }) async {
    final Box box = HiveService.getCategoriesBox();
    final String id = 'cat_${DateTime.now().millisecondsSinceEpoch}';

    final newCategory = CategoryModel(
      id: id,
      name: name.trim(),
      description: description.trim(),
    );

    // Save into Hive Box: Key = id, Value = Map representation
    await box.put(id, newCategory.toMap());

    _categories.add(newCategory);
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // [CRUD - UPDATE]: Modify existing category in Hive Box
  // --------------------------------------------------------------------------
  Future<void> updateCategory({
    required String id,
    required String newName,
    required String newDescription,
  }) async {
    final Box box = HiveService.getCategoriesBox();

    final updatedCategory = CategoryModel(
      id: id,
      name: newName.trim(),
      description: newDescription.trim(),
    );

    // Overwrite in Hive Box by id key
    await box.put(id, updatedCategory.toMap());

    final index = _categories.indexWhere((cat) => cat.id == id);
    if (index != -1) {
      _categories[index] = updatedCategory;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // [CRUD - DELETE]: Remove category from Hive Box
  // --------------------------------------------------------------------------
  Future<void> deleteCategory(String id) async {
    final Box box = HiveService.getCategoriesBox();

    await box.delete(id);
    _categories.removeWhere((cat) => cat.id == id);
    notifyListeners();
  }
}
