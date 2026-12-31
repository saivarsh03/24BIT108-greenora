import 'package:material_ui/material_ui.dart';

/// Categories for gardening workshops, swaps, and community events.
enum GardenEventCategory {
  workshop('Workshop'),
  community('Community'),
  learn('Learn'),
  harvest('Harvest'),
  planting('Planting');

  const GardenEventCategory(this.label);

  final String label;
}

/// Immutable gardening event model supporting upcoming and completed views.
@immutable
class GardenEvent {
  const GardenEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.dateMonth,
    required this.dateDay,
    required this.dateLabel,
    required this.timeRange,
    required this.location,
    required this.category,
    required this.imageAsset,
    required this.semanticLabel,
    required this.fallbackIcon,
    required this.isCompleted,
    this.spotsLeft = 0,
    this.attendeesCount = 0,
  });

  final String id;
  final String title;
  final String description;
  final String dateMonth;
  final String dateDay;
  final String dateLabel;
  final String timeRange;
  final String location;
  final GardenEventCategory category;
  final String imageAsset;
  final String semanticLabel;
  final IconData fallbackIcon;
  final bool isCompleted;
  final int spotsLeft;
  final int attendeesCount;
}
