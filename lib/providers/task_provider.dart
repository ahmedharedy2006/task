// ============================================================================
// Provider: TaskProvider
// Purpose: Handles all CRUD operations, filtering, and status toggles for Tasks.
// 4 CRUD Operations:
//   1. CREATE (Add new task)
//   2. READ   (Get/load tasks from Hive)
//   3. UPDATE (Edit existing task in Hive)
//   4. DELETE (Remove task from Hive)
// ============================================================================

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/task_model.dart';
import '../services/hive_service.dart';

class TaskProvider extends ChangeNotifier {
  // In-memory list of all tasks
  List<TaskModel> _tasks = [];

  // Active category filter ('All' means no category filter)
  String _selectedCategory = 'All';

  // Active status filter ('All', 'Pending', 'Completed')
  String _selectedStatus = 'All';

  // Active search query
  String _searchQuery = '';

  // Loading flag
  bool _isLoading = false;

  // Constructor: Load existing tasks automatically upon creation
  TaskProvider() {
    loadTasks();
  }

  // --------------------------------------------------------------------------
  // Getters
  // --------------------------------------------------------------------------
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;

  // Raw list of all tasks
  List<TaskModel> get allTasks => _tasks;

  // Statistics
  int get totalTasksCount => _tasks.length;
  int get completedTasksCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasksCount => _tasks.where((t) => !t.isCompleted).length;

  double get completionPercentage {
    if (_tasks.isEmpty) return 0.0;
    return (completedTasksCount / totalTasksCount) * 100;
  }

  // Filtered tasks according to category, completion status, and search query
  List<TaskModel> get filteredTasks {
    return _tasks.where((task) {
      // 1. Category Filter
      final matchesCategory = _selectedCategory == 'All' ||
          task.categoryName.toLowerCase() == _selectedCategory.toLowerCase();

      // 2. Status Filter
      final matchesStatus = _selectedStatus == 'All' ||
          (_selectedStatus == 'Completed' && task.isCompleted) ||
          (_selectedStatus == 'Pending' && !task.isCompleted);

      // 3. Search Query Filter
      final matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase().trim()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase().trim());

      return matchesCategory && matchesStatus && matchesSearch;
    }).toList();
  }

  // --------------------------------------------------------------------------
  // Filter & Search Modifiers
  // --------------------------------------------------------------------------
  void setCategoryFilter(String categoryName) {
    _selectedCategory = categoryName;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // [CRUD - READ]: Load all tasks from Hive Box
  // --------------------------------------------------------------------------
  void loadTasks() {
    _isLoading = true;
    notifyListeners();

    try {
      final Box box = HiveService.getTasksBox();
      final List<TaskModel> loadedList = [];

      for (var value in box.values) {
        if (value is Map) {
          loadedList.add(TaskModel.fromMap(value));
        }
      }

      _tasks = loadedList;
    } catch (e) {
      debugPrint('Error loading tasks from Hive: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // [CRUD - CREATE]: Add a new task to Hive Box
  // --------------------------------------------------------------------------
  Future<void> addTask({
    required String title,
    required String description,
    required String categoryName,
  }) async {
    final Box box = HiveService.getTasksBox();
    final String id = 'task_${DateTime.now().millisecondsSinceEpoch}';

    final newTask = TaskModel(
      id: id,
      title: title.trim(),
      description: description.trim(),
      categoryName: categoryName.trim(),
      isCompleted: false,
    );

    // Save into Hive Box: Key = id, Value = Map representation
    await box.put(id, newTask.toMap());

    _tasks.add(newTask);
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // [CRUD - UPDATE]: Modify an existing task in Hive Box
  // --------------------------------------------------------------------------
  Future<void> updateTask({
    required String id,
    required String newTitle,
    required String newDescription,
    required String newCategoryName,
    required bool isCompleted,
  }) async {
    final Box box = HiveService.getTasksBox();

    final updatedTask = TaskModel(
      id: id,
      title: newTitle.trim(),
      description: newDescription.trim(),
      categoryName: newCategoryName.trim(),
      isCompleted: isCompleted,
    );

    // Overwrite in Hive Box by id key
    await box.put(id, updatedTask.toMap());

    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // [CRUD - UPDATE]: Toggle task completion status
  // --------------------------------------------------------------------------
  Future<void> toggleTaskStatus(TaskModel task) async {
    final Box box = HiveService.getTasksBox();
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);

    // Persist new status to Hive
    await box.put(task.id, updatedTask.toMap());

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  // --------------------------------------------------------------------------
  // [CRUD - DELETE]: Remove a task from Hive Box
  // --------------------------------------------------------------------------
  Future<void> deleteTask(String id) async {
    final Box box = HiveService.getTasksBox();

    await box.delete(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
