import 'package:greenora/core/constants/asset_paths.dart';
import 'package:material_ui/material_ui.dart';

/// Supported gardening photography themes across Greenora.
enum GardenImageCategory {
  vegetables,
  flowers,
  organicGardens,
  composting,
  planting,
  watering,
  communityActivities,
}

/// Metadata entry for a curated royalty-free gardening photograph.
@immutable
class GardenPhoto {
  const GardenPhoto({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.assetPath,
    required this.semanticLabel,
    required this.fallbackIcon,
    this.remoteUrl,
    this.licenseNote = 'Royalty-free • Bundled locally for offline reliability',
  });

  final String id;
  final String title;
  final String description;
  final GardenImageCategory category;
  final String assetPath;
  final String semanticLabel;
  final IconData fallbackIcon;

  /// Optional HTTPS royalty-free source URL cached automatically by `AppImage`
  /// when online, falling back seamlessly to [assetPath] when offline.
  final String? remoteUrl;

  final String licenseNote;
}

/// Centralized catalog of curated gardening photography for Greenora.
abstract final class GardenImages {
  static const GardenPhoto vegetables = GardenPhoto(
    id: 'photo_vegetables',
    title: 'Organic Harvest Basket',
    description:
        'Heirloom tomatoes, carrots, radishes, and leafy greens picked fresh.',
    category: GardenImageCategory.vegetables,
    assetPath: AssetPaths.vegetables,
    semanticLabel: 'Freshly harvested organic vegetables in a woven basket',
    fallbackIcon: Icons.eco_rounded,
  );

  static const GardenPhoto flowers = GardenPhoto(
    id: 'photo_flowers',
    title: 'Warm Pollinator Blooms',
    description:
        'Marigolds, cosmos, lavender, and zinnias in soft afternoon light.',
    category: GardenImageCategory.flowers,
    assetPath: AssetPaths.flowers,
    semanticLabel: 'Warm-toned organic flower border with marigolds and lavender',
    fallbackIcon: Icons.local_florist_rounded,
  );

  static const GardenPhoto organicGarden = GardenPhoto(
    id: 'photo_organic_garden',
    title: 'Sunlit Organic Terrace',
    description:
        'Thriving terracotta planters, olive tree, and herbs on warm cream stone.',
    category: GardenImageCategory.organicGardens,
    assetPath: AssetPaths.heroTerrace,
    semanticLabel: 'Sunlit organic terrace garden with terracotta planters',
    fallbackIcon: Icons.yard_rounded,
  );

  static const GardenPhoto herbBeds = GardenPhoto(
    id: 'photo_herb_beds',
    title: 'Raised Cedar Herb Beds',
    description:
        'Basil, lavender, mint, and marigolds growing along a warm gravel path.',
    category: GardenImageCategory.organicGardens,
    assetPath: AssetPaths.gardenCommunity,
    semanticLabel: 'Raised cedar herb beds in an organic garden',
    fallbackIcon: Icons.grass_rounded,
  );

  static const GardenPhoto greenhouse = GardenPhoto(
    id: 'photo_greenhouse',
    title: 'Warm Glasshouse Nook',
    description:
        'Indoor foliage sanctuary with terracotta pots and morning sunlight.',
    category: GardenImageCategory.organicGardens,
    assetPath: AssetPaths.gardenGreenhouse,
    semanticLabel: 'Cozy indoor greenhouse with pothos and terracotta pots',
    fallbackIcon: Icons.park_rounded,
  );

  static const GardenPhoto composting = GardenPhoto(
    id: 'photo_composting',
    title: 'Home Composting Setup',
    description:
        'Cedar compost bin alongside rich dark finished humus and herb trims.',
    category: GardenImageCategory.composting,
    assetPath: AssetPaths.composting,
    semanticLabel: 'Cedar compost bin beside dark finished organic compost soil',
    fallbackIcon: Icons.recycling_rounded,
  );

  static const GardenPhoto planting = GardenPhoto(
    id: 'photo_planting',
    title: 'Potting Young Seedlings',
    description:
        'Gently transplanting a green seedling into handmade terracotta soil.',
    category: GardenImageCategory.planting,
    assetPath: AssetPaths.planting,
    semanticLabel: 'Gardener hands planting a young seedling into a terracotta pot',
    fallbackIcon: Icons.spa_rounded,
  );

  static const GardenPhoto watering = GardenPhoto(
    id: 'photo_watering',
    title: 'Morning Watering Ritual',
    description:
        'Vintage brass watering can misting fresh seedlings in golden light.',
    category: GardenImageCategory.watering,
    assetPath: AssetPaths.watering,
    semanticLabel: 'Brass watering can watering young green herbs in morning sun',
    fallbackIcon: Icons.water_drop_rounded,
  );

  static const GardenPhoto communityActivities = GardenPhoto(
    id: 'photo_community',
    title: 'Neighborhood Garden Day',
    description:
        'Local growers swapping seedlings and tending raised community beds.',
    category: GardenImageCategory.communityActivities,
    assetPath: AssetPaths.communityActivities,
    semanticLabel: 'Neighbors gardening together in a sunlit community garden',
    fallbackIcon: Icons.groups_rounded,
  );

  static const List<GardenPhoto> all = [
    vegetables,
    flowers,
    organicGarden,
    herbBeds,
    greenhouse,
    composting,
    planting,
    watering,
    communityActivities,
  ];

  static List<GardenPhoto> byCategory(GardenImageCategory category) {
    return all.where((photo) => photo.category == category).toList();
  }
}
