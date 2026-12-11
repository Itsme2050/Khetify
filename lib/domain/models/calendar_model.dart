enum TaskCategory {
  sowing,
  harvesting,
  irrigation,
  fertilization,
  pesticide,
  weeding,
  general,
}

enum TaskPriority { low, medium, high, urgent }

enum TaskStatus { pending, inProgress, completed, missed }

class FarmTask {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final DateTime? dueDate;
  final TaskCategory category;
  final TaskPriority priority;
  final TaskStatus status;
  final String cropName;
  final bool hasReminder;
  final int reminderMinutes;

  const FarmTask({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.dueDate,
    required this.category,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.cropName = '',
    this.hasReminder = true,
    this.reminderMinutes = 60,
  });

  FarmTask copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    DateTime? dueDate,
    TaskCategory? category,
    TaskPriority? priority,
    TaskStatus? status,
    String? cropName,
    bool? hasReminder,
    int? reminderMinutes,
  }) {
    return FarmTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      cropName: cropName ?? this.cropName,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  // Sample tasks
  static final List<FarmTask> samples = [
    FarmTask(
      id: '1',
      title: 'Sow Wheat Seeds',
      description: 'Sow wheat seeds in the north field. Use HD-2967 variety.',
      date: DateTime(2026, 11, 15),
      category: TaskCategory.sowing,
      priority: TaskPriority.high,
      cropName: 'Wheat',
    ),
    FarmTask(
      id: '2',
      title: 'Apply Urea Fertilizer',
      description: 'Apply urea at 50kg/acre for the rice crop.',
      date: DateTime(2026, 8, 10),
      category: TaskCategory.fertilization,
      priority: TaskPriority.medium,
      cropName: 'Rice',
    ),
    FarmTask(
      id: '3',
      title: 'Harvest Tomatoes',
      description: 'First harvest of tomatoes from the kitchen garden.',
      date: DateTime(2026, 7, 25),
      category: TaskCategory.harvesting,
      priority: TaskPriority.high,
      cropName: 'Tomato',
    ),
    FarmTask(
      id: '4',
      title: 'Irrigation Schedule',
      description: 'Water the wheat field. Maintain proper moisture.',
      date: DateTime(2026, 12, 1),
      category: TaskCategory.irrigation,
      priority: TaskPriority.medium,
      cropName: 'Wheat',
    ),
    FarmTask(
      id: '5',
      title: 'Neem Oil Spray',
      description: 'Spray neem oil solution to prevent pest attack on cotton.',
      date: DateTime(2026, 9, 5),
      category: TaskCategory.pesticide,
      priority: TaskPriority.high,
      cropName: 'Cotton',
    ),
  ];

  // Helper to get category icon
  static String getCategoryIcon(TaskCategory category) {
    switch (category) {
      case TaskCategory.sowing:
        return '🌱';
      case TaskCategory.harvesting:
        return '🌾';
      case TaskCategory.irrigation:
        return '💧';
      case TaskCategory.fertilization:
        return '🧪';
      case TaskCategory.pesticide:
        return '🐛';
      case TaskCategory.weeding:
        return '🌿';
      case TaskCategory.general:
        return '📋';
    }
  }

  static String getCategoryLabel(TaskCategory category) {
    switch (category) {
      case TaskCategory.sowing:
        return 'Sowing';
      case TaskCategory.harvesting:
        return 'Harvesting';
      case TaskCategory.irrigation:
        return 'Irrigation';
      case TaskCategory.fertilization:
        return 'Fertilization';
      case TaskCategory.pesticide:
        return 'Pesticide';
      case TaskCategory.weeding:
        return 'Weeding';
      case TaskCategory.general:
        return 'General';
    }
  }
}
