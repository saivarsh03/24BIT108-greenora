import 'package:material_ui/material_ui.dart';

/// Immutable hero banner item displayed in the Home dashboard carousel.
@immutable
class HeroBannerItem {
  const HeroBannerItem({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imageAsset,
    required this.targetTabIndex,
  });

  final String id;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String imageAsset;
  final int targetTabIndex;
}

/// Immutable KPI metric displayed in the Home statistics grid.
@immutable
class DashboardStat {
  const DashboardStat({
    required this.id,
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
    this.usePlumAccent = false,
  });

  final String id;
  final String label;
  final String value;
  final String trend;
  final IconData icon;
  final bool usePlumAccent;
}

/// Immutable featured garden card item for the Home dashboard.
@immutable
class FeaturedGarden {
  const FeaturedGarden({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.plantCount,
    required this.rating,
    required this.imageAsset,
  });

  final String id;
  final String name;
  final String location;
  final String category;
  final int plantCount;
  final double rating;
  final String imageAsset;
}

/// Immutable upcoming community or workshop event item.
@immutable
class UpcomingEvent {
  const UpcomingEvent({
    required this.id,
    required this.title,
    required this.dateMonth,
    required this.dateDay,
    required this.time,
    required this.location,
    required this.spotsLeft,
    required this.category,
  });

  final String id;
  final String title;
  final String dateMonth;
  final String dateDay;
  final String time;
  final String location;
  final int spotsLeft;
  final String category;
}

/// Immutable announcement card displayed on the Home dashboard.
@immutable
class AnnouncementItem {
  const AnnouncementItem({
    required this.id,
    required this.tag,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.icon,
    this.isHighlighted = false,
  });

  final String id;
  final String tag;
  final String title;
  final String message;
  final String timestamp;
  final IconData icon;
  final bool isHighlighted;
}

/// Immutable quick-action shortcut button on the Home dashboard.
@immutable
class QuickActionItem {
  const QuickActionItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.feedbackMessage,
    this.targetTabIndex,
    this.usePlumAccent = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final String feedbackMessage;
  final int? targetTabIndex;
  final bool usePlumAccent;
}
