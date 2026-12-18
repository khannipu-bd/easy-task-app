import 'package:flutter_test/flutter_test.dart';
import 'package:easy_task/data/models/task_model.dart';

void main() {
  group('TaskModel Unit Tests', () {
    test('TaskModel should instantiate with correct initial values', () {
      final dueDate = DateTime(2025, 5, 1, 10, 0);
      final task = TaskModel(
        id: 'task-123',
        title: 'Buy Groceries',
        description: 'Milk, Bread, Eggs',
        dueDate: dueDate,
        category: 'Shopping',
      );

      expect(task.id, 'task-123');
      expect(task.title, 'Buy Groceries');
      expect(task.description, 'Milk, Bread, Eggs');
      expect(task.dueDate, dueDate);
      expect(task.category, 'Shopping');
      expect(task.isCompleted, false);
    });

    test('TaskModel should correctly convert to and from JSON', () {
      final dueDate = DateTime(2025, 5, 1, 10, 0);
      final originalTask = TaskModel(
        id: 'task-456',
        title: 'Write Unit Tests',
        description: 'Cover Riverpod providers and widgets',
        dueDate: dueDate,
        category: 'Work',
        isCompleted: true,
      );

      final json = originalTask.toJson();
      expect(json['id'], 'task-456');
      expect(json['title'], 'Write Unit Tests');
      expect(json['description'], 'Cover Riverpod providers and widgets');
      expect(json['dueDate'], dueDate.toIso8601String());
      expect(json['category'], 'Work');
      expect(json['isCompleted'], true);

      final restoredTask = TaskModel.fromJson(json);
      expect(restoredTask.id, originalTask.id);
      expect(restoredTask.title, originalTask.title);
      expect(restoredTask.description, originalTask.description);
      expect(restoredTask.dueDate, originalTask.dueDate);
      expect(restoredTask.category, originalTask.category);
      expect(restoredTask.isCompleted, originalTask.isCompleted);
    });
  });
}
