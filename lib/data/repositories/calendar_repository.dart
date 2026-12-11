import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';
import 'package:khetify/domain/models/calendar_model.dart';

/// Repository for farm calendar tasks with Hive persistence
class CalendarRepository {
  /// Load all tasks from Storage
  List<FarmTask> loadTasks() {
    try {
      final tasksJson = (Storage.get<List<dynamic>>(
        AppConstants.calendarBox, 'tasks',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();

      if (tasksJson.isEmpty) {
        return FarmTask.samples;
      }

      return tasksJson
          .map((json) => _deserializeTask(json))
          .where((t) => t != null)
          .cast<FarmTask>()
          .toList();
    } catch (e) {
      return FarmTask.samples;
    }
  }

  /// Save all tasks to Storage
  void saveTasks(List<FarmTask> tasks) {
    try {
      final serialized = tasks
          .map((t) => _serializeTask(t))
          .toList();
      Storage.set(AppConstants.calendarBox, 'tasks', serialized);
    } catch (_) {}
  }

  /// Add a single task
  void addTask(FarmTask task) {
    final tasks = loadTasks();
    tasks.insert(0, task);
    saveTasks(tasks);
  }

  /// Update a task
  void updateTask(FarmTask updatedTask) {
    final tasks = loadTasks();
    final index = tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index >= 0) {
      tasks[index] = updatedTask;
      saveTasks(tasks);
    }
  }

  /// Delete a task
  void deleteTask(String id) {
    final tasks = loadTasks();
    tasks.removeWhere((t) => t.id == id);
    saveTasks(tasks);
  }

  /// Serialize FarmTask to JSON string
  String _serializeTask(FarmTask task) {
    final map = {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'date': task.date.millisecondsSinceEpoch,
      'dueDate': task.dueDate?.millisecondsSinceEpoch,
      'category': task.category.index,
      'priority': task.priority.index,
      'status': task.status.index,
      'cropName': task.cropName,
      'hasReminder': task.hasReminder,
      'reminderMinutes': task.reminderMinutes,
    };
    return jsonEncode(map);
  }

  /// Deserialize JSON string to FarmTask
  FarmTask? _deserializeTask(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return FarmTask(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
        dueDate: map['dueDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'] as int)
            : null,
        category: TaskCategory.values[map['category'] as int? ?? 0],
        priority: TaskPriority.values[map['priority'] as int? ?? 0],
        status: TaskStatus.values[map['status'] as int? ?? 0],
        cropName: map['cropName'] as String? ?? '',
        hasReminder: map['hasReminder'] as bool? ?? true,
        reminderMinutes: map['reminderMinutes'] as int? ?? 60,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Riverpod provider for CalendarRepository
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepository();
});
