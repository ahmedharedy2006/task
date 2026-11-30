// ============================================================================
// Screen 2: HomeScreen (Tasky Dashboard)
// Purpose: Main productivity dashboard with:
//   - Bottom Navigation Bar (Tasks Tab & Categories Tab)
//   - Circular Progress Hero Card ("Daily Overview")
//   - Status Tabs (All, Active, Completed)
//   - Clean Teal-Border Task Cards with Checkbox Toggle
//   - 4 CRUD Operations for Tasks
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/task_provider.dart';
import 'category_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Active Bottom Navigation Tab: 0 = Tasks, 1 = Categories
  int _currentTabIndex = 0;

  // --------------------------------------------------------------------------
  // Dialog to [CREATE] or [UPDATE] a Task
  // --------------------------------------------------------------------------
  void _showTaskDialog(BuildContext context, {TaskModel? taskToEdit}) {
    final isEditing = taskToEdit != null;
    final categories = context.read<CategoryProvider>().categories;

    final titleController = TextEditingController(
      text: isEditing ? taskToEdit.title : '',
    );
    final descController = TextEditingController(
      text: isEditing ? taskToEdit.description : '',
    );

    String selectedCategory = isEditing
        ? taskToEdit.categoryName
        : (categories.isNotEmpty ? categories.first.name : 'General');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                isEditing ? 'Edit Task' : 'Create New Task',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 1. Task Title
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Task Title',
                        hintText: 'e.g., Study Mobile App Lecture',
                        prefixIcon: const Icon(Icons.title_rounded, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Task Description
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Description (Optional)',
                        hintText: 'Notes, links, or instructions',
                        prefixIcon: const Icon(Icons.notes_rounded, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3. Category Selector
                    DropdownButtonFormField<String>(
                      initialValue: categories.any((c) => c.name == selectedCategory)
                          ? selectedCategory
                          : (categories.isNotEmpty ? categories.first.name : null),
                      decoration: InputDecoration(
                        labelText: 'Category',
                        prefixIcon: const Icon(Icons.folder_outlined, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: categories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat.name,
                          child: Text(cat.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedCategory = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final desc = descController.text.trim();

                    // Direct if validation
                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a task title'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    final taskProvider = context.read<TaskProvider>();

                    if (isEditing) {
                      // [CRUD: UPDATE]
                      await taskProvider.updateTask(
                        id: taskToEdit.id,
                        newTitle: title,
                        newDescription: desc,
                        newCategoryName: selectedCategory,
                        isCompleted: taskToEdit.isCompleted,
                      );
                    } else {
                      // [CRUD: CREATE]
                      await taskProvider.addTask(
                        title: title,
                        description: desc,
                        categoryName: selectedCategory,
                      );
                    }

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEditing ? 'Task updated successfully!' : 'Task created successfully!',
                          ),
                          backgroundColor: const Color(0xFF00796B),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Text(isEditing ? 'Update' : 'Save Task'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --------------------------------------------------------------------------
  // Confirmation Dialog for [DELETE] Operation
  // --------------------------------------------------------------------------
  void _confirmDeleteTask(BuildContext context, TaskModel task) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Delete Task'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                // [CRUD: DELETE]
                await context.read<TaskProvider>().deleteTask(task.id);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Task "${task.title}" deleted.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final user = authProvider.currentUser;
    final tasks = taskProvider.filteredTasks;
    final categories = categoryProvider.categories;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF9),

      // Clean App Bar
      appBar: AppBar(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.task_alt_rounded, size: 24),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tasky',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                Text(
                  user != null ? 'Hello, ${user.name}' : 'Task Management',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Logout
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),

      // Bottom Navigation Bar (Makes Tasky structurally distinct from Store app)
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTabIndex,
        indicatorColor: const Color(0xFFE0F2F1),
        backgroundColor: Colors.white,
        elevation: 4,
        onDestinationSelected: (idx) {
          setState(() => _currentTabIndex = idx);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box, color: Color(0xFF00796B)),
            label: 'My Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder_rounded, color: Color(0xFF00796B)),
            label: 'Categories',
          ),
        ],
      ),

      // FAB for Adding Task (Active in Tasks Tab)
      floatingActionButton: _currentTabIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF00796B),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('New Task'),
              onPressed: () {
                if (categories.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please add at least one category first!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                _showTaskDialog(context);
              },
            )
          : null,

      // Body toggles based on Bottom Navigation Bar Tab
      body: _currentTabIndex == 1
          ? const CategoryScreen() // Embedded Category management tab!
          : Column(
              children: [
                // ------------------------------------------------------------
                // 1. Dashboard Hero Progress Card ("Today's Overview")
                // ------------------------------------------------------------
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF004D40), Color(0xFF00796B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF004D40).withAlpha(40),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Left metrics column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Today's Progress",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${taskProvider.completedTasksCount} of ${taskProvider.totalTasksCount} tasks completed',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(35),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  taskProvider.pendingTasksCount == 0 && taskProvider.totalTasksCount > 0
                                      ? '🎉 All Caught Up!'
                                      : '⏳ ${taskProvider.pendingTasksCount} tasks remaining',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Right Circular Progress Meter
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 65,
                              height: 65,
                              child: CircularProgressIndicator(
                                value: taskProvider.totalTasksCount == 0
                                    ? 0
                                    : (taskProvider.completedTasksCount / taskProvider.totalTasksCount),
                                strokeWidth: 6,
                                backgroundColor: Colors.white.withAlpha(40),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF80CBC4)),
                              ),
                            ),
                            Text(
                              '${taskProvider.completionPercentage.toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ------------------------------------------------------------
                // 2. Search Field
                // ------------------------------------------------------------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search tasks or notes...',
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00796B)),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    onChanged: (text) {
                      taskProvider.setSearchQuery(text);
                    },
                  ),
                ),

                const SizedBox(height: 10),

                // ------------------------------------------------------------
                // 3. Status Filter Tabs (All / Pending / Done)
                // ------------------------------------------------------------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      _buildStatusFilterChip('All', taskProvider),
                      const SizedBox(width: 8),
                      _buildStatusFilterChip('Pending', taskProvider),
                      const SizedBox(width: 8),
                      _buildStatusFilterChip('Completed', taskProvider),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ------------------------------------------------------------
                // 4. Horizontal Category Filter Chips
                // ------------------------------------------------------------
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: const Text('All Categories'),
                          selected: taskProvider.selectedCategory == 'All',
                          selectedColor: const Color(0xFFE0F2F1),
                          checkmarkColor: const Color(0xFF00796B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          onSelected: (_) => taskProvider.setCategoryFilter('All'),
                        ),
                      ),
                      ...categories.map((cat) {
                        final isSelected =
                            taskProvider.selectedCategory.toLowerCase() == cat.name.toLowerCase();
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(cat.name),
                            selected: isSelected,
                            selectedColor: const Color(0xFFE0F2F1),
                            checkmarkColor: const Color(0xFF00796B),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            onSelected: (val) =>
                                taskProvider.setCategoryFilter(val ? cat.name : 'All'),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ------------------------------------------------------------
                // 5. [CRUD: GET/READ] - Tasks List with Left-Accent Border
                // ------------------------------------------------------------
                Expanded(
                  child: taskProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : tasks.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.checklist_rounded,
                                      size: 64, color: Colors.grey.shade300),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'No tasks found!',
                                    style: TextStyle(color: Colors.grey, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap "+ New Task" below to add a to-do item.',
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(left: 14, right: 14, bottom: 85),
                              itemCount: tasks.length,
                              itemBuilder: (context, index) {
                                final task = tasks[index];

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border(
                                      left: BorderSide(
                                        color: task.isCompleted
                                            ? Colors.teal.shade200
                                            : const Color(0xFF00796B),
                                        width: 4.5,
                                      ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(8),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Header Row: Checkbox, Title, Edit, Delete
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Circular checkbox toggle
                                            InkWell(
                                              borderRadius: BorderRadius.circular(20),
                                              onTap: () => taskProvider.toggleTaskStatus(task),
                                              child: Padding(
                                                padding: const EdgeInsets.only(right: 10, top: 2),
                                                child: Icon(
                                                  task.isCompleted
                                                      ? Icons.check_circle_rounded
                                                      : Icons.radio_button_unchecked_rounded,
                                                  color: task.isCompleted
                                                      ? const Color(0xFF00796B)
                                                      : Colors.grey.shade400,
                                                  size: 24,
                                                ),
                                              ),
                                            ),

                                            // Title & Description
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    task.title,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 15,
                                                      decoration: task.isCompleted
                                                          ? TextDecoration.lineThrough
                                                          : null,
                                                      color: task.isCompleted
                                                          ? Colors.grey.shade500
                                                          : Colors.black87,
                                                    ),
                                                  ),
                                                  if (task.description.isNotEmpty) ...[
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      task.description,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey.shade600,
                                                        decoration: task.isCompleted
                                                            ? TextDecoration.lineThrough
                                                            : null,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),

                                            // Edit & Delete actions
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.edit_outlined,
                                                      size: 18, color: Colors.blue),
                                                  constraints: const BoxConstraints(),
                                                  padding: const EdgeInsets.all(4),
                                                  tooltip: 'Edit',
                                                  onPressed: () => _showTaskDialog(
                                                    context,
                                                    taskToEdit: task,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                IconButton(
                                                  icon: const Icon(Icons.delete_outline_rounded,
                                                      size: 18, color: Colors.red),
                                                  constraints: const BoxConstraints(),
                                                  padding: const EdgeInsets.all(4),
                                                  tooltip: 'Delete',
                                                  onPressed: () =>
                                                      _confirmDeleteTask(context, task),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 8),

                                        // Bottom Row: Category Pill & Status indicator
                                        Row(
                                          children: [
                                            // Category Pill
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE0F2F1),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.folder_outlined,
                                                      size: 12, color: Color(0xFF00796B)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    task.categoryName,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.bold,
                                                      color: Color(0xFF00796B),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            const Spacer(),

                                            if (task.isCompleted)
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE0F2F1),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'Completed',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF00796B),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
    );
  }

  // Helper for Status Filter Pill
  Widget _buildStatusFilterChip(String label, TaskProvider provider) {
    final isSelected = provider.selectedStatus == label;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => provider.setStatusFilter(label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF00796B) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF00796B) : Colors.grey.shade300,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
