import 'package:material_ui/material_ui.dart';

/// Categories of in-app notifications shown in the Notification Center.
enum AppNotificationCategory {
  announcement('Announcement', Icons.campaign_rounded),
  event('Event', Icons.event_available_rounded),
  reminder('Reminder', Icons.notifications_active_outlined);

  const AppNotificationCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Immutable in-app notification item.
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timeLabel,
    required this.targetRoute,
  });

  final String id;
  final String title;
  final String body;
  final AppNotificationCategory category;
  final String timeLabel;
  final String targetRoute;
}
