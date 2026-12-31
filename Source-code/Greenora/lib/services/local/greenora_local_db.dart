import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

/// Unified offline-first local database backed by `hive_ce`.
///
/// Organizes Greenora's persisted records into dedicated named boxes:
/// - [profileBox] — user profile details & avatar bytes
/// - [gardensBox] — joined gardens & favorite/saved gardens
/// - [communityBox] — user-created posts, likes & comments
/// - [learningBox] — completed topics, step indices & bookmarked guides
/// - [tasksBox] — personal gardening tasks CRUD records
/// - [eventsBox] — registered gardening event IDs
/// - [settingsBox] — theme mode & schema metadata
class GreenoraLocalDb {
  GreenoraLocalDb();

  static final GreenoraLocalDb instance = GreenoraLocalDb();

  static const int schemaVersion = 1;

  static const String profileBox = 'greenora_profile_box';
  static const String gardensBox = 'greenora_gardens_box';
  static const String communityBox = 'greenora_community_box';
  static const String learningBox = 'greenora_learning_box';
  static const String tasksBox = 'greenora_tasks_box';
  static const String eventsBox = 'greenora_events_box';
  static const String settingsBox = 'greenora_settings_box';

  static const List<String> allBoxNames = [
    profileBox,
    gardensBox,
    communityBox,
    learningBox,
    tasksBox,
    eventsBox,
    settingsBox,
  ];

  // Canonical keys
  static const String keySchemaVersion = 'schema_version';
  static const String keyProfile = 'user_profile';
  static const String keyFavoriteGardens = 'favorite_garden_ids';
  static const String keyJoinedGardens = 'joined_garden_ids';
  static const String keyUserPosts = 'user_created_posts';
  static const String keyLikedPosts = 'liked_post_ids';
  static const String keyCommentsByPost = 'comments_by_post';
  static const String keyCompletedTopics = 'completed_topic_ids';
  static const String keyCompletedSteps = 'completed_steps_by_topic';
  static const String keyBookmarkedTopics = 'bookmarked_topic_ids';
  static const String keyTasks = 'gardening_tasks';
  static const String keyRegisteredEvents = 'registered_event_ids';
  static const String keyThemeMode = 'theme_mode';

  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Initializes Hive for Flutter (or [testDirectoryPath] in unit tests) and
  /// opens every application box safely.
  Future<void> init({String? testDirectoryPath}) async {
    if (_initialized) return;

    try {
      if (testDirectoryPath != null) {
        Hive.init(testDirectoryPath);
      } else {
        await Hive.initFlutter();
      }

      for (final name in allBoxNames) {
        if (!Hive.isBoxOpen(name)) {
          await Hive.openBox<String>(name);
        }
      }

      final settings = Hive.box<String>(settingsBox);
      await settings.put(keySchemaVersion, '$schemaVersion');
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  /// Closes all open boxes (useful in unit tests simulating app restart).
  Future<void> close() async {
    await Hive.close();
    _initialized = false;
  }

  Box<String>? _box(String name) {
    if (!_initialized || !Hive.isBoxOpen(name)) {
      return null;
    }
    return Hive.box<String>(name);
  }

  String? readString(String boxName, String key) {
    try {
      return _box(boxName)?.get(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeString(String boxName, String key, String value) async {
    try {
      await _box(boxName)?.put(key, value);
    } catch (_) {
      // Keep UI responsive on transient storage write errors.
    }
  }

  List<String>? readStringList(String boxName, String key) {
    final raw = readString(boxName, key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> writeStringList(
    String boxName,
    String key,
    List<String> values,
  ) async {
    await writeString(boxName, key, jsonEncode(values));
  }

  Map<String, dynamic>? readJsonMap(String boxName, String key) {
    final raw = readString(boxName, key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> writeJsonMap(
    String boxName,
    String key,
    Map<String, dynamic> map,
  ) async {
    await writeString(boxName, key, jsonEncode(map));
  }

  List<Map<String, dynamic>>? readJsonList(String boxName, String key) {
    final raw = readString(boxName, key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> writeJsonList(
    String boxName,
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    await writeString(boxName, key, jsonEncode(list));
  }

  /// Clears all user data from every Greenora Hive box.
  Future<void> clearAll() async {
    if (!_initialized) return;
    for (final name in allBoxNames) {
      if (Hive.isBoxOpen(name)) {
        await Hive.box<String>(name).clear();
      }
    }
    await writeString(settingsBox, keySchemaVersion, '$schemaVersion');
  }
}

final greenoraLocalDbProvider = Provider<GreenoraLocalDb>(
  (ref) => GreenoraLocalDb.instance,
);
