import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/data/repositories/calendar_repository.dart';
import 'package:khetify/domain/models/calendar_model.dart';

class CalendarNotifier extends StateNotifier<List<FarmTask>> {
  final CalendarRepository _repository;

  CalendarNotifier()
      : _repository = CalendarRepository(),
        super([]) {
    _loadTasks();
  }

  void _loadTasks() {
    state = _repository.loadTasks();
  }

  void _persist() {
    _repository.saveTasks(state);
  }

  /// Add a new task
  void addTask(FarmTask task) {
    state = [task, ...state];
    _repository.addTask(task);
  }

  /// Update an existing task
  void updateTask(FarmTask updatedTask) {
    state = state.map((task) {
      return task.id == updatedTask.id ? updatedTask : task;
    }).toList();
    _repository.updateTask(updatedTask);
  }

  /// Delete a task by ID
  void deleteTask(String id) {
    state = state.where((task) => task.id != id).toList();
    _repository.deleteTask(id);
  }

  /// Toggle task completion status
  void toggleTaskStatus(String id) {
    state = state.map((task) {
      if (task.id == id) {
        final newStatus = task.status == TaskStatus.completed
            ? TaskStatus.pending
            : TaskStatus.completed;
        final updated = task.copyWith(status: newStatus);
        _repository.updateTask(updated);
        return updated;
      }
      return task;
    }).toList();
  }

  /// Get tasks for a specific date
  List<FarmTask> getTasksForDate(DateTime date) {
    return state.where((task) {
      return task.date.year == date.year &&
          task.date.month == date.month &&
          task.date.day == date.day;
    }).toList();
  }

  /// Get upcoming tasks within a number of days
  List<FarmTask> getUpcomingTasks(int days) {
    final now = DateTime.now();
    final end = now.add(Duration(days: days));
    return state.where((task) {
      return task.date.isAfter(now.subtract(const Duration(days: 1))) &&
          task.date.isBefore(end) &&
          task.status != TaskStatus.completed;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Count of pending tasks
  int get pendingCount =>
      state.where((t) => t.status != TaskStatus.completed).length;

  /// Count of completed tasks
  int get completedCount =>
      state.where((t) => t.status == TaskStatus.completed).length;
}

final calendarProvider =
    StateNotifierProvider<CalendarNotifier, List<FarmTask>>(
  (ref) => CalendarNotifier(),
);
