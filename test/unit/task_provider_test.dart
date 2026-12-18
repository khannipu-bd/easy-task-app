import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:easy_task/data/models/task_model.dart';
import 'package:easy_task/providers/task_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz.initializeTimeZones();
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return null;
        });
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TaskProvider & TaskNotifier Unit Tests', () {
    test('searchQueryProvider should update query state correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(searchQueryProvider), '');

      container.read(searchQueryProvider.notifier).state = 'Meeting';
      expect(container.read(searchQueryProvider), 'Meeting');
    });

    test('TaskNotifier should add, toggle, and delete tasks', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Initially empty
      expect(container.read(taskProvider), isEmpty);

      final task = TaskModel(
        id: 't-1',
        title: 'Complete CI setup',
        description: 'Add GitHub Actions workflow',
        dueDate: DateTime.now().add(const Duration(hours: 1)),
        category: 'Work',
      );

      // Add Task
      await container.read(taskProvider.notifier).addTask(task);
      final tasksAfterAdd = container.read(taskProvider);
      expect(tasksAfterAdd.length, 1);
      expect(tasksAfterAdd.first.title, 'Complete CI setup');
      expect(tasksAfterAdd.first.isCompleted, false);

      // Toggle Task Status
      await container.read(taskProvider.notifier).toggleTaskStatus(task);
      final tasksAfterToggle = container.read(taskProvider);
      expect(tasksAfterToggle.first.isCompleted, true);

      // Delete Task
      await container.read(taskProvider.notifier).deleteTask('t-1');
      expect(container.read(taskProvider), isEmpty);
    });
  });
}
