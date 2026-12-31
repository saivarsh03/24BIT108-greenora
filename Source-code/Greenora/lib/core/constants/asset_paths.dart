/// Centralized asset path constants for Greenora.
///
/// Register every new asset file under its corresponding directory in
/// `pubspec.yaml` and expose its constant here rather than using raw strings.
abstract final class AssetPaths {
  // Base directories
  static const String imagesDir = 'assets/images';
  static const String onboardingImagesDir = 'assets/images/onboarding';
  static const String plantImagesDir = 'assets/images/plants';
  static const String locationImagesDir = 'assets/images/locations';
  static const String iconsDir = 'assets/icons';
  static const String illustrationsDir = 'assets/illustrations';
  static const String fontsDir = 'assets/fonts';

  // Core curated gardening photography (offline-bundled, royalty-free)
  static const String heroTerrace = 'assets/images/hero_terrace.jpg';
  static const String gardenGreenhouse = 'assets/images/garden_greenhouse.jpg';
  static const String gardenCommunity = 'assets/images/garden_community.jpg';
  static const String vegetables = 'assets/images/vegetables.jpg';
  static const String flowers = 'assets/images/flowers.jpg';
  static const String composting = 'assets/images/composting.jpg';
  static const String planting = 'assets/images/planting.jpg';
  static const String watering = 'assets/images/watering.jpg';
  static const String communityActivities =
      'assets/images/community_activities.jpg';
}
