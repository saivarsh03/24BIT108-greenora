import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable daily or weekly gardening task shown on My Progress.
@immutable
class GardeningTask {
  const GardeningTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}

/// Achievement badge dynamically unlocked from real Greenora activity.
@immutable
class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
    this.usePlumAccent = false,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
  final bool usePlumAccent;
}

/// Weekly activity bar data point.
@immutable
class DailyActivityPoint {
  const DailyActivityPoint({
    required this.dayLabel,
    required this.value,
  });

  final String dayLabel;
  final double value;
}

/// Aggregated snapshot combining gardens, lessons, events, tasks, and badges.
@immutable
class ProgressSummary {
  const ProgressSummary({
    required this.joinedGardensCount,
    required this.totalGardensCount,
    required this.completedLessonsCount,
    required this.totalLessonsCount,
    required this.completedStepsCount,
    required this.totalStepsCount,
    required this.registeredEventsCount,
    required this.totalUpcomingEventsCount,
    required this.completedTasksCount,
    required this.totalTasksCount,
    required this.achievements,
    required this.weeklyActivity,
  });

  final int joinedGardensCount;
  final int totalGardensCount;
  final int completedLessonsCount;
  final int totalLessonsCount;
  final int completedStepsCount;
  final int totalStepsCount;
  final int registeredEventsCount;
  final int totalUpcomingEventsCount;
  final int completedTasksCount;
  final int totalTasksCount;
  final List<AchievementBadge> achievements;
  final List<DailyActivityPoint> weeklyActivity;

  double get gardensRatio => totalGardensCount == 0
      ? 0
      : (joinedGardensCount / totalGardensCount).clamp(0.0, 1.0);
  double get lessonsRatio => totalStepsCount == 0
      ? 0
      : (completedStepsCount / totalStepsCount).clamp(0.0, 1.0);
  double get eventsRatio => totalUpcomingEventsCount == 0
      ? 0
      : (registeredEventsCount / totalUpcomingEventsCount).clamp(0.0, 1.0);
  double get tasksRatio => totalTasksCount == 0
      ? 0
      : (completedTasksCount / totalTasksCount).clamp(0.0, 1.0);

  double get overallProgress =>
      ((gardensRatio + lessonsRatio + eventsRatio + tasksRatio) / 4)
          .clamp(0.0, 1.0);

  int get unlockedAchievementsCount =>
      achievements.where((badge) => badge.unlocked).length;
}

/// Manages locally persisted completion state for gardening tasks.
class GardeningTasksNotifier extends Notifier<Set<String>> {
  static const String storageKey = 'greenora_tasks_completed_v1';

  static const List<GardeningTask> defaultTasks = [
    GardeningTask(
      id: 'task_water_herbs',
      title: 'Water Morning Herbs',
      subtitle: 'Check top two inches of terracotta soil first',
      icon: Icons.water_drop_outlined,
    ),
    GardeningTask(
      id: 'task_turn_compost',
      title: 'Aerate Compost Bin',
      subtitle: 'Add a handful of dry leaves and mix well',
      icon: Icons.recycling_rounded,
    ),
    GardeningTask(
      id: 'task_prune_basil',
      title: 'Pinch Sweet Basil Tips',
      subtitle: 'Encourage fuller branching before flowering',
      icon: Icons.content_cut_rounded,
    ),
    GardeningTask(
      id: 'task_rotate_pots',
      title: 'Rotate Indoor Planters',
      subtitle: 'Quarter turn for even morning sunlight',
      icon: Icons.wb_sunny_outlined,
    ),
  ];

  @override
  Set<String> build() {
    unawaited(hydrate());
    return const {'task_water_herbs'};
  }

  Future<void> hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(storageKey);
      if (saved != null && ref.mounted) {
        state = saved.toSet();
      }
    } catch (_) {
      // Fall back to default starter state gracefully.
    }
  }

  void toggleTask(String taskId) {
    final next = Set<String>.from(state);
    if (!next.remove(taskId)) {
      next.add(taskId);
    }
    state = next;
    unawaited(_persist(next));
  }

  Future<void> _persist(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, ids.toList());
    } catch (_) {
      // Keep UI responsive on transient storage errors.
    }
  }
}

final gardeningTasksProvider =
    NotifierProvider<GardeningTasksNotifier, Set<String>>(
  GardeningTasksNotifier.new,
);

/// Aggregates live metrics across Explore, Learn, Events, and Tasks.
final progressSummaryProvider = Provider<ProgressSummary>((ref) {
  final exploreState = ref.watch(exploreProvider);
  final learnState = ref.watch(learnProvider);
  final eventsState = ref.watch(eventsProvider);
  final completedTaskIds = ref.watch(gardeningTasksProvider);

  final joinedGardens = exploreState.joinedGardenIds.length;
  final totalGardens = ExploreSeedData.gardens.length;

  final completedLessons = learnState.completedIds.length;
  final totalLessons = LearnSeedData.topics.length;
  final completedSteps = learnState.totalCompletedSteps;
  final totalSteps = learnState.totalStepsCount;

  final upcomingTotal =
      EventsSeedData.events.where((event) => !event.isCompleted).length;
  final registeredEvents = eventsState.rsvpEventIds.length;

  final completedTasks = completedTaskIds.length;
  final totalTasks = GardeningTasksNotifier.defaultTasks.length;

  final achievements = [
    AchievementBadge(
      id: 'ach_first_sprout',
      title: 'First Sprout',
      description: 'Complete at least 1 gardening task',
      icon: Icons.spa_rounded,
      unlocked: completedTasks >= 1,
    ),
    AchievementBadge(
      id: 'ach_community_root',
      title: 'Community Root',
      description: 'Join 1 or more neighborhood gardens',
      icon: Icons.yard_rounded,
      unlocked: joinedGardens >= 1,
      usePlumAccent: true,
    ),
    AchievementBadge(
      id: 'ach_curious_grower',
      title: 'Curious Grower',
      description: 'Finish 1 complete Learning Hub guide',
      icon: Icons.menu_book_rounded,
      unlocked: completedLessons >= 1,
    ),
    AchievementBadge(
      id: 'ach_event_regular',
      title: 'Event Regular',
      description: 'Register for an upcoming workshop',
      icon: Icons.event_available_rounded,
      unlocked: registeredEvents >= 1,
      usePlumAccent: true,
    ),
    AchievementBadge(
      id: 'ach_task_keeper',
      title: 'Task Keeper',
      description: 'Complete all daily gardening tasks',
      icon: Icons.verified_rounded,
      unlocked: completedTasks >= totalTasks && totalTasks > 0,
    ),
    AchievementBadge(
      id: 'ach_eco_champion',
      title: 'Eco Champion',
      description: 'Reach 50% overall Greenora progress',
      icon: Icons.emoji_events_rounded,
      unlocked: ((joinedGardens / totalGardens) +
                  (completedSteps / (totalSteps == 0 ? 1 : totalSteps)) +
                  (registeredEvents / (upcomingTotal == 0 ? 1 : upcomingTotal)) +
                  (completedTasks / totalTasks)) /
              4 >=
          0.5,
      usePlumAccent: true,
    ),
  ];

  final todayBoost =
      (completedTasks + completedSteps + registeredEvents + joinedGardens)
          .clamp(0, 8)
          .toDouble();

  final weeklyActivity = [
    const DailyActivityPoint(dayLabel: 'M', value: 2),
    const DailyActivityPoint(dayLabel: 'T', value: 4),
    const DailyActivityPoint(dayLabel: 'W', value: 3),
    const DailyActivityPoint(dayLabel: 'T', value: 5),
    const DailyActivityPoint(dayLabel: 'F', value: 4),
    const DailyActivityPoint(dayLabel: 'S', value: 6),
    DailyActivityPoint(dayLabel: 'S', value: todayBoost.clamp(1.0, 8.0)),
  ];

  return ProgressSummary(
    joinedGardensCount: joinedGardens,
    totalGardensCount: totalGardens,
    completedLessonsCount: completedLessons,
    totalLessonsCount: totalLessons,
    completedStepsCount: completedSteps,
    totalStepsCount: totalSteps,
    registeredEventsCount: registeredEvents,
    totalUpcomingEventsCount: upcomingTotal,
    completedTasksCount: completedTasks,
    totalTasksCount: totalTasks,
    achievements: achievements,
    weeklyActivity: weeklyActivity,
  );
});
