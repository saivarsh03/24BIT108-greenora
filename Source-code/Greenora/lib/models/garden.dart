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

/// Amenity or facility available at a garden.
@immutable
class GardenFacility {
  const GardenFacility({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// Recurring or upcoming activity hosted at a garden.
@immutable
class GardenActivity {
  const GardenActivity({
    required this.title,
    required this.schedule,
    required this.description,
    required this.icon,
  });

  final String title;
  final String schedule;
  final String description;
  final IconData icon;
}

/// Immutable domain model representing a garden listing in Greenora.
@immutable
class Garden {
  const Garden({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.category,
    required this.memberCount,
    required this.rating,
    required this.imageAsset,
    required this.galleryAssets,
    required this.semanticLabel,
    required this.fallbackIcon,
    required this.openingHours,
    required this.establishedDate,
    required this.highlights,
    required this.facilities,
    required this.activities,
    required this.sampleMembers,
    required this.organizer,
  });

  final String id;
  final String name;
  final String location;
  final String address;
  final double latitude;
  final double longitude;
  final String description;
  final GardenCategory category;
  final int memberCount;
  final double rating;
  final String imageAsset;
  final List<String> galleryAssets;
  final String semanticLabel;
  final IconData fallbackIcon;
  final String openingHours;
  final DateTime establishedDate;
  final List<String> highlights;
  final List<GardenFacility> facilities;
  final List<GardenActivity> activities;
  final List<String> sampleMembers;
  final String organizer;
}
