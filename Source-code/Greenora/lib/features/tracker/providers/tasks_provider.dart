import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:greenora/services/local/tasks_storage.dart';

/// Default starter tasks shown on first launch before the user customizes them.
List<GardeningTaskItem> buildDefaultGardeningTasks() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    GardeningTaskItem(
      id: 'task_water_herbs',
      title: 'Water Morning Herbs',
      description: 'Check top two inches of terracotta soil before watering.',
      dueDate: today,
      category: GardeningTaskCategory.watering,
      isCompleted: true,
    ),
    GardeningTaskItem(
      id: 'task_turn_compost',
      title: 'Aerate Compost Bin',
      description: 'Add a handful of dry leaves and mix the top layer well.',
      dueDate: today.add(const Duration(days: 1)),
      category: GardeningTaskCategory.compost,
    ),
    GardeningTaskItem(
      id: 'task_prune_basil',
      title: 'Pinch Sweet Basil Tips',
      description: 'Trim just above leaf nodes to encourage fuller branching.',
      dueDate: today.add(const Duration(days: 2)),
      category: GardeningTaskCategory.pruning,
    ),
    GardeningTaskItem(
      id: 'task_rotate_pots',
      title: 'Rotate Indoor Planters',
      description: 'Give windowsill pots a quarter turn for balanced light.',
      dueDate: today.add(const Duration(days: 3)),
      category: GardeningTaskCategory.general,
    ),
  ];
}

/// Manages full local CRUD and completion state for gardening tasks.
class TasksManagerNotifier extends Notifier<List<GardeningTaskItem>> {
  late final TasksStorage _storage;

  @override
  List<GardeningTaskItem> build() {
    _storage = ref.watch(tasksStorageProvider);
    unawaited(hydrate());
    return buildDefaultGardeningTasks();
  }

  /// Restores persisted tasks from local storage if present.
  Future<void> hydrate() async {
    final saved = await _storage.loadTasks();
    if (saved != null && ref.mounted) {
      state = saved;
    }
  }

  void addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required GardeningTaskCategory category,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final task = GardeningTaskItem(
      id: 'task_${DateTime.now().microsecondsSinceEpoch}',
      title: trimmedTitle,
      description: description.trim(),
      dueDate: dueDate,
      category: category,
    );

    final next = [task, ...state];
    state = next;
    unawaited(_storage.saveTasks(next));
  }

  void updateTask({
    required String taskId,
    required String title,
    required String description,
    required DateTime dueDate,
    required GardeningTaskCategory category,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final next = [
      for (final task in state)
        if (task.id == taskId)
          task.copyWith(
            title: trimmedTitle,
            description: description.trim(),
            dueDate: dueDate,
            category: category,
          )
        else
          task,
    ];
    state = next;
    unawaited(_storage.saveTasks(next));
  }

  void toggleTask(String taskId) {
    final next = [
      for (final task in state)
        if (task.id == taskId)
          task.copyWith(isCompleted: !task.isCompleted)
        else
          task,
    ];
    state = next;
    unawaited(_storage.saveTasks(next));
  }

  void deleteTask(String taskId) {
    final next = state.where((task) => task.id != taskId).toList();
    state = next;
    unawaited(_storage.saveTasks(next));
  }
}

final tasksManagerProvider =
    NotifierProvider<TasksManagerNotifier, List<GardeningTaskItem>>(
  TasksManagerNotifier.new,
);

/// Pending tasks sorted by earliest due date first.
final pendingTasksProvider = Provider<List<GardeningTaskItem>>((ref) {
  final tasks = ref.watch(tasksManagerProvider);
  final pending = tasks.where((task) => !task.isCompleted).toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return pending;
});

/// Completed tasks sorted by most recent due date first.
final completedTasksProvider = Provider<List<GardeningTaskItem>>((ref) {
  final tasks = ref.watch(tasksManagerProvider);
  final completed = tasks.where((task) => task.isCompleted).toList()
    ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
  return completed;
});
