import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  /// Nullable so callers keep default seeded bookmark until user writes once.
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

/// `shared_preferences`-backed storage for Learning Hub progress.
class SharedPreferencesLearningStorage implements LearningProgressStorage {
  const SharedPreferencesLearningStorage();

  static const String completedTopicsKey = 'greenora_learn_completed_topics_v1';
  static const String completedStepsKey = 'greenora_learn_completed_steps_v1';
  static const String bookmarksKey = 'greenora_learn_bookmarks_v1';

  @override
  Future<LearningProgressSnapshot> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final completedTopics =
          (prefs.getStringList(completedTopicsKey) ?? const <String>[]).toSet();
      final savedBookmarks = prefs.getStringList(bookmarksKey)?.toSet();

      final stepsMap = <String, Set<int>>{};
      final rawSteps = prefs.getString(completedStepsKey);
      if (rawSteps != null && rawSteps.isNotEmpty) {
        final decoded = jsonDecode(rawSteps);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (value is List) {
              stepsMap[entry.key] = value.whereType<int>().toSet();
            }
          }
        }
      }

      return LearningProgressSnapshot(
        completedTopicIds: completedTopics,
        completedStepsByTopic: stepsMap,
        bookmarkedTopicIds: savedBookmarks,
      );
    } catch (_) {
      return const LearningProgressSnapshot();
    }
  }

  @override
  Future<void> saveProgress({
    required Set<String> completedTopicIds,
    required Map<String, Set<int>> completedStepsByTopic,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        completedTopicsKey,
        completedTopicIds.toList(),
      );
      final encoded = <String, List<int>>{
        for (final entry in completedStepsByTopic.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value.toList()..sort(),
      };
      await prefs.setString(completedStepsKey, jsonEncode(encoded));
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }

  @override
  Future<void> saveBookmarks(Set<String> bookmarkedTopicIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(bookmarksKey, bookmarkedTopicIds.toList());
    } catch (_) {
      // Keep UI responsive on transient storage issues.
    }
  }
}

final learningProgressStorageProvider = Provider<LearningProgressStorage>(
  (ref) => const SharedPreferencesLearningStorage(),
);
