import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/task_local_data_source.dart';
import '../data/datasources/notification_service.dart';
import '../data/models/task_model.dart';

final taskDataSourceProvider = Provider((ref) => TaskLocalDataSource());

class TaskNotifier extends StateNotifier<List<TaskModel>> {
  final TaskLocalDataSource _dataSource;

  TaskNotifier(this._dataSource) : super([]) {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    state = await _dataSource.getTasks();
  }

  Future<void> addTask(TaskModel task) async {
    await _dataSource.addTask(task);
    await NotificationService.scheduleNotification(
      id: task.id,
      title: 'Task Reminder ⏰',
      body: task.title,
      scheduledDate: task.dueDate,
    );
    await _loadTasks();
  }

  Future<void> updateTask(TaskModel updatedTask) async {
    await _dataSource.updateTask(updatedTask);
    await NotificationService.cancelNotification(updatedTask.id);
    if (!updatedTask.isCompleted) {
      await NotificationService.scheduleNotification(
        id: updatedTask.id,
        title: 'Task Updated ⏰',
        body: updatedTask.title,
        scheduledDate: updatedTask.dueDate,
      );
    }
    await _loadTasks();
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    task.isCompleted = !task.isCompleted;
    await _dataSource.updateTask(task);
    if (task.isCompleted) await NotificationService.cancelNotification(task.id);
    await _loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _dataSource.deleteTask(id);
    await NotificationService.cancelNotification(id);
    await _loadTasks();
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, List<TaskModel>>((
  ref,
) {
  return TaskNotifier(ref.watch(taskDataSourceProvider));
});

final searchQueryProvider = StateProvider<String>((ref) => '');
