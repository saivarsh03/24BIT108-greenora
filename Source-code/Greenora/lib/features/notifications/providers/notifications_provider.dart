import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/models/app_notification.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seeded announcements, event notices, and care reminders.
abstract final class NotificationSeedData {
  static const List<AppNotification> items = [
    AppNotification(
      id: 'notif_mulch_dropoff',
      title: 'Weekend Winter Mulch Drop-Off',
      body:
          'Fresh screened compost opens Saturday 8 AM–noon at Cedar Community Beds.',
      category: AppNotificationCategory.announcement,
      timeLabel: '2h ago',
      targetRoute: AppRoutes.community,
    ),
    AppNotification(
      id: 'notif_frost_alert',
      title: 'Cooler nights ahead this weekend',
      body:
          'Bring tender basil pots indoors or top-dress beds with warm mulch.',
      category: AppNotificationCategory.announcement,
      timeLabel: '5h ago',
      targetRoute: AppRoutes.home,
    ),
    AppNotification(
      id: 'notif_repotting_event',
      title: 'Terracotta Repotting Workshop',
      body: 'Jan 04 • 10:00 AM at Warm Glasshouse Nook — 6 spots remaining.',
      category: AppNotificationCategory.event,
      timeLabel: 'Yesterday',
      targetRoute: AppRoutes.events,
    ),
    AppNotification(
      id: 'notif_seed_swap_event',
      title: 'Winter Seed & Cutting Swap',
      body: 'Bring spare herb cuttings or seeds to Old Mill Square on Jan 11.',
      category: AppNotificationCategory.event,
      timeLabel: 'Dec 29',
      targetRoute: AppRoutes.events,
    ),
    AppNotification(
      id: 'notif_water_reminder',
      title: 'Water Morning Herbs',
      body: 'Check the top two inches of terracotta soil before watering.',
      category: AppNotificationCategory.reminder,
      timeLabel: 'Today • 8:00 AM',
      targetRoute: AppRoutes.tasks,
    ),
    AppNotification(
      id: 'notif_compost_reminder',
      title: 'Aerate Compost Bin',
      body: 'Mix in dry leaves today to keep airflow balanced and odor-free.',
      category: AppNotificationCategory.reminder,
      timeLabel: 'Tomorrow',
      targetRoute: AppRoutes.tasks,
    ),
  ];
}

/// Immutable state for the Notification Center.
@immutable
class NotificationsState {
  const NotificationsState({
    this.readIds = const {},
    this.selectedCategory,
    this.unreadOnly = false,
  });

  final Set<String> readIds;
  final AppNotificationCategory? selectedCategory;
  final bool unreadOnly;

  NotificationsState copyWith({
    Set<String>? readIds,
    AppNotificationCategory? selectedCategory,
    bool clearCategory = false,
    bool? unreadOnly,
  }) {
    return NotificationsState(
      readIds: readIds ?? this.readIds,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      unreadOnly: unreadOnly ?? this.unreadOnly,
    );
  }
}

/// Manages persistent read/unread status for in-app notifications using
/// Hive CE (`greenora_settings_box`) with `shared_preferences` fallback.
class NotificationsNotifier extends Notifier<NotificationsState> {
  static const String keyReadIds = 'read_notification_ids';
  static const String prefsFallbackKey = 'greenora_read_notifications_v1';

  late final GreenoraLocalDb _db;

  @override
  NotificationsState build() {
    _db = ref.watch(greenoraLocalDbProvider);
    unawaited(hydrate());
    return const NotificationsState();
  }

  Future<void> hydrate() async {
    try {
      if (_db.isInitialized) {
        final saved = _db.readStringList(
          GreenoraLocalDb.settingsBox,
          keyReadIds,
        );
        if (saved != null && ref.mounted) {
          state = state.copyWith(readIds: {...saved, ...state.readIds});
        }
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(prefsFallbackKey);
      if (saved != null && ref.mounted) {
        state = state.copyWith(readIds: {...saved, ...state.readIds});
      }
    } catch (_) {
      // Keep UI responsive on storage errors.
    }
  }

  Future<void> _persist(Set<String> ids) async {
    try {
      if (_db.isInitialized) {
        await _db.writeStringList(
          GreenoraLocalDb.settingsBox,
          keyReadIds,
          ids.toList(),
        );
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(prefsFallbackKey, ids.toList());
    } catch (_) {
      // Keep UI responsive.
    }
  }

  void markAsRead(String notificationId) {
    if (state.readIds.contains(notificationId)) return;
    final next = Set<String>.from(state.readIds)..add(notificationId);
    state = state.copyWith(readIds: next);
    unawaited(_persist(next));
  }

  void toggleRead(String notificationId) {
    final next = Set<String>.from(state.readIds);
    if (!next.remove(notificationId)) {
      next.add(notificationId);
    }
    state = state.copyWith(readIds: next);
    unawaited(_persist(next));
  }

  void markAllAsRead() {
    final allIds = {for (final item in NotificationSeedData.items) item.id};
    state = state.copyWith(readIds: allIds);
    unawaited(_persist(allIds));
  }

  void selectCategory(AppNotificationCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void toggleUnreadOnly() {
    state = state.copyWith(unreadOnly: !state.unreadOnly);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
  NotificationsNotifier.new,
);

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final readIds = ref.watch(notificationsProvider).readIds;
  return NotificationSeedData.items
      .where((item) => !readIds.contains(item.id))
      .length;
});

final filteredNotificationsProvider = Provider<List<AppNotification>>((ref) {
  final state = ref.watch(notificationsProvider);
  return NotificationSeedData.items.where((item) {
    if (state.unreadOnly && state.readIds.contains(item.id)) {
      return false;
    }
    if (state.selectedCategory != null &&
        item.category != state.selectedCategory) {
      return false;
    }
    return true;
  }).toList();
});
