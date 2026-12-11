import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_card.dart';
import 'package:khetify/core/widgets/app_button.dart';
import 'package:khetify/core/widgets/app_empty_state.dart';
import 'package:khetify/domain/models/calendar_model.dart';
import 'package:khetify/presentation/providers/calendar_provider.dart';
import 'package:khetify/core/utils/app_utils.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _selectedDate;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _pageController = PageController(initialPage: 12 * 12); // ~12 years
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasks = ref.watch(calendarProvider);
    final tasksForDate = ref.read(calendarProvider.notifier).getTasksForDate(_selectedDate);
    final pendingCount = ref.read(calendarProvider.notifier).pendingCount;
    final completedCount = ref.read(calendarProvider.notifier).completedCount;
    final totalCount = tasks.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(theme, pendingCount, completedCount, totalCount),

            // Calendar strip
            _buildCalendarStrip(theme),

            // Tasks section
            Expanded(
              child: tasksForDate.isEmpty
                  ? AppEmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'No tasks for this day',
                      subtitle: 'Tap + to add a farming task',
                      actionLabel: 'Add Task',
                      onAction: _showAddTaskDialog,
                    )
                  : _buildTaskList(theme, tasksForDate),
            ),

            // Add button
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AppButton(
                label: 'Add New Task',
                onPressed: _showAddTaskDialog,
                icon: Icons.add_rounded,
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, int pending, int completed, int total) {
    final progress = total > 0 ? completed / total : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
                splashRadius: 20,
              ),
              const Spacer(),
              Text(
                'Smart Calendar',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const ConnectivityIndicator(),
              AppSpacing.hGapSm,
              IconButton(
                icon: const Icon(Icons.filter_list_rounded),
                onPressed: () {},
                splashRadius: 20,
              ),
            ],
          ),
          AppSpacing.vGapSm,

          // Progress ring
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: 1.s,
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 4,
                            backgroundColor: theme.colorScheme.surfaceVariant,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                        Text(
                          '${(value * 100).round()}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              AppSpacing.hGapMd,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Farm Progress',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$completed of $total tasks completed',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildCalendarStrip(ThemeData theme) {
    final now = DateTime.now();
    final daysInMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    final firstDayOfWeek = DateTime(_selectedDate.year, _selectedDate.month, 1).weekday;

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          // Month/Year header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    onPressed: () {
                      setState(() {
                        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
                      });
                    },
                    splashRadius: 16,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    onPressed: () {
                      setState(() {
                        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
                      });
                    },
                    splashRadius: 16,
                  ),
                ],
              ),
            ],
          ),
          AppSpacing.vGapSm,

          // Day names
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) {
              return SizedBox(
                width: 36,
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
          AppSpacing.vGapSm,

          // Days grid
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: List.generate(42, (index) {
              final day = index - firstDayOfWeek + 2;
              if (day < 1 || day > daysInMonth) {
                return const SizedBox(width: 36, height: 36);
              }

              final date = DateTime(_selectedDate.year, _selectedDate.month, day);
              final isSelected = date.isSameDay(_selectedDate);
              final isToday = date.isSameDay(now);
              final hasTasks = ref.read(calendarProvider.notifier).getTasksForDate(date).isNotEmpty;

              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: AnimatedContainer(
                  duration: 200.ms,
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : isToday
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      if (hasTasks && !isSelected)
                        Positioned(
                          bottom: 4,
                          child: Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildTaskList(ThemeData theme, List<FarmTask> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      physics: const BouncingScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index < tasks.length - 1 ? AppSpacing.sm : 0),
          child: _buildTaskCard(theme, task, index),
        );
      },
    );
  }

  Widget _buildTaskCard(ThemeData theme, FarmTask task, int index) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.dangerRed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(calendarProvider.notifier).deleteTask(task.id);
        HapticFeedback.mediumImpact();
      },
      child: AppCard(
        padding: const EdgeInsets.all(14),
        animate: true,
        animationDelay: index * 80,
        child: InkWell(
          onTap: () => _showTaskDetail(task),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () {
                  ref.read(calendarProvider.notifier).toggleTaskStatus(task.id);
                  HapticFeedback.lightImpact();
                },
                child: AnimatedContainer(
                  duration: 300.ms,
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: task.status == TaskStatus.completed
                        ? AppColors.primary
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: task.status == TaskStatus.completed
                          ? AppColors.primary
                          : theme.colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  child: task.status == TaskStatus.completed
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                      : null,
                ),
              ),
              AppSpacing.hGapSm,

              // Task info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          FarmTask.getCategoryIcon(task.category),
                          style: const TextStyle(fontSize: 14),
                        ),
                        AppSpacing.hGapXs,
                        Expanded(
                          child: Text(
                            task.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: task.status == TaskStatus.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.status == TaskStatus.completed
                                  ? theme.colorScheme.onSurfaceVariant
                                  : theme.colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      AppSpacing.vGapXs,
                      Text(
                        task.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              // Time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(
                    task.priority == TaskPriority.high || task.priority == TaskPriority.urgent
                        ? Icons.flag_rounded
                        : Icons.flag_outlined,
                    size: 16,
                    color: _getPriorityColor(task.priority),
                  ),
                  AppSpacing.vGapXs,
                  Text(
                    '${task.date.hour.toString().padLeft(2, '0')}:${task.date.minute.toString().padLeft(2, '0')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppColors.healthyGreen;
      case TaskPriority.medium:
        return AppColors.warningYellow;
      case TaskPriority.high:
        return AppColors.accent;
      case TaskPriority.urgent:
        return AppColors.dangerRed;
    }
  }

  void _showAddTaskDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _AddTaskSheet(
        onAdd: (task) {
          ref.read(calendarProvider.notifier).addTask(task);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showTaskDetail(FarmTask task) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(FarmTask.getCategoryIcon(task.category), style: const TextStyle(fontSize: 24)),
                  AppSpacing.hGapSm,
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.vGapMd,
              if (task.description.isNotEmpty) ...[
                Text(
                  task.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                AppSpacing.vGapMd,
              ],
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 16),
                  AppSpacing.hGapSm,
                  Text(AppUtils.formatDate(task.date)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(task.priority).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      task.priority.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _getPriorityColor(task.priority),
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.vGapMd,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(calendarProvider.notifier).toggleTaskStatus(task.id);
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        task.status == TaskStatus.completed
                            ? Icons.undo_rounded
                            : Icons.check_rounded,
                      ),
                      label: Text(
                        task.status == TaskStatus.completed
                            ? 'Mark Pending'
                            : 'Mark Complete',
                      ),
                    ),
                  ),
                  AppSpacing.hGapSm,
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.dangerRed),
                    onPressed: () {
                      ref.read(calendarProvider.notifier).deleteTask(task.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1: return 'st';
      case 2: return 'nd';
      case 3: return 'rd';
      default: return 'th';
    }
  }
}

class _AddTaskSheet extends StatefulWidget {
  final Function(FarmTask) onAdd;

  const _AddTaskSheet({required this.onAdd});

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TaskCategory _category = TaskCategory.general;
  TaskPriority _priority = TaskPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AppSpacing.vGapLg,
            Text(
              'Add New Task',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSpacing.vGapMd,

            // Title
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                hintText: 'e.g., Apply fertilizer to wheat',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            AppSpacing.vGapMd,

            // Description
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Add details about this task',
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            AppSpacing.vGapMd,

            // Category
            Text('Category', style: theme.textTheme.labelLarge),
            AppSpacing.vGapSm,
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: TaskCategory.values.map((category) {
                final isSelected = _category == category;
                return ChoiceChip(
                  selected: isSelected,
                  label: Text(FarmTask.getCategoryLabel(category)),
                  avatar: Text(FarmTask.getCategoryIcon(category)),
                  onSelected: (_) => setState(() => _category = category),
                  selectedColor: AppColors.primary.withOpacity(0.1),
                );
              }).toList(),
            ),
            AppSpacing.vGapMd,

            // Priority
            Text('Priority', style: theme.textTheme.labelLarge),
            AppSpacing.vGapSm,
            SegmentedButton<TaskPriority>(
              segments: TaskPriority.values.map((p) {
                return ButtonSegment(
                  value: p,
                  label: Text(p.name[0].toUpperCase() + p.name.substring(1)),
                );
              }).toList(),
              selected: {_priority},
              onSelectionChanged: (set) => setState(() => _priority = set.first),
            ),

            AppSpacing.vGapMd,

            // Date
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 16),
                AppSpacing.hGapSm,
                Text(AppUtils.formatDateFull(_selectedDate)),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) setState(() => _selectedDate = date);
                  },
                  child: const Text('Change'),
                ),
              ],
            ),

            AppSpacing.vGapMd,

            AppButton(
              label: 'Add Task',
              onPressed: () {
                if (_titleController.text.trim().isEmpty) return;
                widget.onAdd(FarmTask(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: _titleController.text.trim(),
                  description: _descriptionController.text.trim(),
                  date: _selectedDate,
                  category: _category,
                  priority: _priority,
                ));
              },
              icon: Icons.add_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

