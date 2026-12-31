import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for persisting personal gardening tasks locally.
abstract class TasksStorage {
  Future<List<GardeningTaskItem>?> loadTasks();

  Future<void> saveTasks(List<GardeningTaskItem> tasks);
}

/// Offline-first storage backed by Hive CE ([GreenoraLocalDb]), falling back
/// cleanly to `shared_preferences` when Hive boxes are not opened.
class SharedPreferencesTasksStorage implements TasksStorage {
  const SharedPreferencesTasksStorage({this.db});

  static const String tasksKey = 'greenora_gardening_tasks_v2';
  final GreenoraLocalDb? db;

  @override
  Future<List<GardeningTaskItem>?> loadTasks() async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        final list = activeDb.readJsonList(
          GreenoraLocalDb.tasksBox,
          GreenoraLocalDb.keyTasks,
        );
        if (list == null) return null;
        return list
            .map(GardeningTaskItem.fromJson)
            .where((task) => task.id.isNotEmpty)
            .toList();
      }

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
      final payload = tasks.map((task) => task.toJson()).toList();
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeJsonList(
          GreenoraLocalDb.tasksBox,
          GreenoraLocalDb.keyTasks,
          payload,
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tasksKey, jsonEncode(payload));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final tasksStorageProvider = Provider<TasksStorage>(
  (ref) => SharedPreferencesTasksStorage(
    db: ref.watch(greenoraLocalDbProvider),
  ),
);
