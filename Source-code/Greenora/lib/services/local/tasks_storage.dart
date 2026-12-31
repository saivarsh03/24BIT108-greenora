import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting personal gardening tasks locally.
abstract class TasksStorage {
  Future<List<GardeningTaskItem>?> loadTasks();

  Future<void> saveTasks(List<GardeningTaskItem> tasks);
}

/// `shared_preferences`-backed JSON storage for gardening tasks.
class SharedPreferencesTasksStorage implements TasksStorage {
  const SharedPreferencesTasksStorage();

  static const String tasksKey = 'greenora_gardening_tasks_v2';

  @override
  Future<List<GardeningTaskItem>?> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(tasksKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return null;
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(GardeningTaskItem.fromJson)
          .where((task) => task.id.isNotEmpty)
          .toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveTasks(List<GardeningTaskItem> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = tasks.map((task) => task.toJson()).toList();
      await prefs.setString(tasksKey, jsonEncode(payload));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final tasksStorageProvider = Provider<TasksStorage>(
  (ref) => const SharedPreferencesTasksStorage(),
);
