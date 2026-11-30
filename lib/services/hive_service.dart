// ============================================================================
// Service: HiveService
// Purpose: Handles Hive initialization and exposes references to opened Hive Boxes.
// Rules: Only Hive & Hive Flutter are used for local persistence.
// ============================================================================

import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  // Constant names for the Hive boxes to ensure consistent naming
  static const String usersBoxName = 'users_box';
  static const String categoriesBoxName = 'categories_box';
  static const String tasksBoxName = 'tasks_box';

  // Initialize Hive Flutter and open all required local storage boxes
  static Future<void> init() async {
    // 1. Initialize Hive with the default directory for Flutter apps
    await Hive.initFlutter();

    // 2. Open the users box to store registered accounts (Authentication)
    final userBox = await Hive.openBox(usersBoxName);

    // 3. Open the categories box to store category objects
    final categoryBox = await Hive.openBox(categoriesBoxName);

    // 4. Open the tasks box to store to-do task items
    final taskBox = await Hive.openBox(tasksBoxName);

    // 5. Seed some initial sample data if the app is launched for the first time
    await _seedInitialDataIfEmpty(userBox, categoryBox, taskBox);
  }

  // Getters to easily access the opened boxes from anywhere in the app
  static Box getUsersBox() => Hive.box(usersBoxName);
  static Box getCategoriesBox() => Hive.box(categoriesBoxName);
  static Box getTasksBox() => Hive.box(tasksBoxName);

  // Helper method: Seed initial demo user, categories, and sample tasks
  static Future<void> _seedInitialDataIfEmpty(Box userBox, Box catBox, Box taskBox) async {
    // 1. Check if user box is empty, add a default demo user for presentations
    if (userBox.isEmpty) {
      await userBox.put('admin@tasky.com', {
        'id': 'user_admin',
        'name': 'Task Manager',
        'email': 'admin@tasky.com',
        'password': '1234',
      });
    }

    // 2. Check if category box has no records, add default categories
    if (catBox.isEmpty) {
      // Category 1: Work
      await catBox.put('cat_1', {
        'id': 'cat_1',
        'name': 'Work',
        'description': 'Office tasks, meetings, and deadlines',
      });

      // Category 2: Study
      await catBox.put('cat_2', {
        'id': 'cat_2',
        'name': 'Study',
        'description': 'College lectures, exams, and practical projects',
      });

      // Category 3: Personal
      await catBox.put('cat_3', {
        'id': 'cat_3',
        'name': 'Personal',
        'description': 'Daily routines, shopping, and habits',
      });
    }

    // 3. Check if task box has no records, add initial tasks
    if (taskBox.isEmpty) {
      // Task 1
      await taskBox.put('task_1', {
        'id': 'task_1',
        'title': 'Prepare Flutter Presentation',
        'description': 'Review Provider state management and Hive CRUD operations',
        'categoryName': 'Study',
        'isCompleted': false,
      });

      // Task 2
      await taskBox.put('task_2', {
        'id': 'task_2',
        'title': 'Submit Practical Project Report',
        'description': 'Review Word documentation with team members',
        'categoryName': 'Study',
        'isCompleted': true,
      });

      // Task 3
      await taskBox.put('task_3', {
        'id': 'task_3',
        'title': 'Weekly Team Sync Meeting',
        'description': 'Discuss project progress and assign remaining tasks',
        'categoryName': 'Work',
        'isCompleted': false,
      });
    }
  }
}
