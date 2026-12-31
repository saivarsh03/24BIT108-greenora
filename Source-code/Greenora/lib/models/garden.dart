import 'package:material_ui/material_ui.dart';

/// Categories used to filter gardens in Explore Gardens.
enum GardenCategory {
  community('Community'),
  organic('Organic'),
  herbs('Herbs'),
  indoor('Indoor'),
  flowers('Flowers'),
  vegetables('Vegetables');

  const GardenCategory(this.label);

  final String label;
}

/// Sort modes available in Explore Gardens.
enum GardenSortOption {
  mostMembers('Most Members'),
  topRated('Top Rated'),
  newest('Newest'),
  nameAZ('Name (A–Z)');

  const GardenSortOption(this.label);

  final String label;
}

/// Immutable domain model representing a garden listing in Greenora.
@immutable
class Garden {
  const Garden({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.category,
    required this.memberCount,
    required this.rating,
    required this.imageAsset,
    required this.semanticLabel,
    required this.fallbackIcon,
    required this.openingHours,
    required this.establishedDate,
    required this.highlights,
    required this.organizer,
  });

  final String id;
  final String name;
  final String location;
  final String description;
  final GardenCategory category;
  final int memberCount;
  final double rating;
  final String imageAsset;
  final String semanticLabel;
  final IconData fallbackIcon;
  final String openingHours;
  final DateTime establishedDate;
  final List<String> highlights;
  final String organizer;
}
