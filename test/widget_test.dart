import 'package:flutter_test/flutter_test.dart';
import 'package:task_app/models/category_model.dart';
import 'package:task_app/models/task_model.dart';
import 'package:task_app/models/user_model.dart';

void main() {
  test('Tasky Models serialization and deserialization test', () {
    // 1. Test UserModel
    final user = UserModel(
      id: 'u1',
      name: 'Sarah',
      email: 'sarah@tasky.com',
      password: 'password123',
    );
    final userMap = user.toMap();
    final restoredUser = UserModel.fromMap(userMap);
    expect(restoredUser.email, 'sarah@tasky.com');
    expect(restoredUser.name, 'Sarah');

    // 2. Test CategoryModel
    final category = CategoryModel(
      id: 'cat_work',
      name: 'Work',
      description: 'Office deadlines',
    );
    final catMap = category.toMap();
    final restoredCat = CategoryModel.fromMap(catMap);
    expect(restoredCat.name, 'Work');

    // 3. Test TaskModel (Simplified: Title, Description, Category, Completion)
    final task = TaskModel(
      id: 't1',
      title: 'Finish College Report',
      description: 'Review with team',
      categoryName: 'Study',
      isCompleted: false,
    );
    final taskMap = task.toMap();
    final restoredTask = TaskModel.fromMap(taskMap);
    expect(restoredTask.title, 'Finish College Report');
    expect(restoredTask.categoryName, 'Study');
    expect(restoredTask.isCompleted, false);

    // Test copyWith
    final updatedTask = restoredTask.copyWith(isCompleted: true);
    expect(updatedTask.isCompleted, true);
  });
}
