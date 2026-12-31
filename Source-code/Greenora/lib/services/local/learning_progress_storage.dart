import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted snapshot of Learning Hub progress and bookmarks.
class LearningProgressSnapshot {
  const LearningProgressSnapshot({
    this.completedTopicIds = const {},
    this.completedStepsByTopic = const {},
    this.bookmarkedTopicIds,
  });

  final Set<String> completedTopicIds;
  final Map<String, Set<int>> completedStepsByTopic;
  final Set<String>? bookmarkedTopicIds;
}

/// Abstraction for persisting learning progress locally.
abstract class LearningProgressStorage {
  Future<LearningProgressSnapshot> load();

  Future<void> saveProgress({
    required Set<String> completedTopicIds,
    required Map<String, Set<int>> completedStepsByTopic,
  });

  Future<void> saveBookmarks(Set<String> bookmarkedTopicIds);
}

/// Offline-first storage backed by Hive CE ([GreenoraLocalDb]), falling back
/// cleanly to `shared_preferences` when Hive boxes are not opened.
class SharedPreferencesLearningStorage implements LearningProgressStorage {
  const SharedPreferencesLearningStorage({this.db});

  static const String completedTopicsKey = 'greenora_learn_completed_topics_v1';
  static const String completedStepsKey = 'greenora_learn_completed_steps_v1';
  static const String bookmarksKey = 'greenora_learn_bookmarks_v1';

  final GreenoraLocalDb? db;

  @override
  Future<LearningProgressSnapshot> load() async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        final completedTopics = (activeDb.readStringList(
                  GreenoraLocalDb.learningBox,
                  GreenoraLocalDb.keyCompletedTopics,
                ) ??
                const <String>[])
            .toSet();
        final savedBookmarks = activeDb
            .readStringList(
              GreenoraLocalDb.learningBox,
              GreenoraLocalDb.keyBookmarkedTopics,
            )
            ?.toSet();
        final rawSteps = activeDb.readJsonMap(
          GreenoraLocalDb.learningBox,
          GreenoraLocalDb.keyCompletedSteps,
        );
        return LearningProgressSnapshot(
          completedTopicIds: completedTopics,
          completedStepsByTopic: _decodeStepsMap(rawSteps),
          bookmarkedTopicIds: savedBookmarks,
        );
      }

      final prefs = await SharedPreferences.getInstance();
      final completedTopics =
          (prefs.getStringList(completedTopicsKey) ?? const <String>[]).toSet();
      final savedBookmarks = prefs.getStringList(bookmarksKey)?.toSet();

      Map<String, dynamic>? decodedSteps;
      final rawSteps = prefs.getString(completedStepsKey);
      if (rawSteps != null && rawSteps.isNotEmpty) {
        final decoded = jsonDecode(rawSteps);
        if (decoded is Map<String, dynamic>) {
          decodedSteps = decoded;
        }
      }

      return LearningProgressSnapshot(
        completedTopicIds: completedTopics,
        completedStepsByTopic: _decodeStepsMap(decodedSteps),
        bookmarkedTopicIds: savedBookmarks,
      );
    } catch (_) {
      return const LearningProgressSnapshot();
    }
  }

  Map<String, Set<int>> _decodeStepsMap(Map<String, dynamic>? decoded) {
    final stepsMap = <String, Set<int>>{};
    if (decoded == null) return stepsMap;
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is List) {
        stepsMap[entry.key] = value.whereType<int>().toSet();
      }
    }
    return stepsMap;
  }

  @override
  Future<void> saveProgress({
    required Set<String> completedTopicIds,
    required Map<String, Set<int>> completedStepsByTopic,
  }) async {
    try {
      final encoded = <String, dynamic>{
        for (final entry in completedStepsByTopic.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value.toList()..sort(),
      };
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeStringList(
          GreenoraLocalDb.learningBox,
          GreenoraLocalDb.keyCompletedTopics,
          completedTopicIds.toList(),
        );
        await activeDb.writeJsonMap(
          GreenoraLocalDb.learningBox,
          GreenoraLocalDb.keyCompletedSteps,
          encoded,
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        completedTopicsKey,
        completedTopicIds.toList(),
      );
      await prefs.setString(completedStepsKey, jsonEncode(encoded));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }

  @override
  Future<void> saveBookmarks(Set<String> bookmarkedTopicIds) async {
    try {
      final activeDb = db ?? GreenoraLocalDb.instance;
      if (activeDb.isInitialized) {
        await activeDb.writeStringList(
          GreenoraLocalDb.learningBox,
          GreenoraLocalDb.keyBookmarkedTopics,
          bookmarkedTopicIds.toList(),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(bookmarksKey, bookmarkedTopicIds.toList());
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final learningProgressStorageProvider = Provider<LearningProgressStorage>(
  (ref) => SharedPreferencesLearningStorage(
    db: ref.watch(greenoraLocalDbProvider),
  ),
);
