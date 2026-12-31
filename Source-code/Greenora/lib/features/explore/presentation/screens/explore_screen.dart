import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:material_ui/material_ui.dart';

/// Explore tab for discovering plants, flowers, vegetables, and green spaces.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const List<String> _categories = [
    'All',
    'Indoor',
    'Succulents',
    'Herbs',
    'Vegetables',
    'Flowers',
  ];

  static const List<_ExploreCardData> _items = [
    _ExploreCardData(
      title: 'Monstera Deliciosa',
      category: 'Indoor',
      careLevel: 'Easy • Bright indirect light',
      photo: GardenImages.organicGarden,
    ),
    _ExploreCardData(
      title: 'Terracotta Jade Plant',
      category: 'Succulents',
      careLevel: 'Beginner • Low water',
      photo: GardenImages.greenhouse,
    ),
    _ExploreCardData(
      title: 'Sweet Basil Pot',
      category: 'Herbs',
      careLevel: 'Easy • Full sun',
      photo: GardenImages.herbBeds,
    ),
    _ExploreCardData(
      title: 'Heirloom Harvest Basket',
      category: 'Vegetables',
      careLevel: 'Seasonal • Organic soil',
      photo: GardenImages.vegetables,
    ),
    _ExploreCardData(
      title: 'Warm Pollinator Border',
      category: 'Flowers',
      careLevel: 'Full sun • Bee-friendly',
      photo: GardenImages.flowers,
    ),
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredItems = _selectedCategory == 'All'
        ? _items
        : _items.where((item) => item.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: ListView(
        key: const PageStorageKey<String>('explore_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Text(
            'Discover plants, flowers, and organic spaces suited to your light.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final category in _categories)
                ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final item in filteredItems) ...[
            Card(
              child: Padding(
                padding: AppSpacing.compactCardPadding,
                child: Row(
                  children: [
                    AppImage(
                      assetPath: item.photo.assetPath,
                      width: 72,
                      height: 72,
                      cacheWidth: 240,
                      borderRadius: AppRadius.mdAll,
                      semanticLabel: item.photo.semanticLabel,
                      fallbackIcon: item.photo.fallbackIcon,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.careLevel,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _ExploreCardData {
  const _ExploreCardData({
    required this.title,
    required this.category,
    required this.careLevel,
    required this.photo,
  });

  final String title;
  final String category;
  final String careLevel;
  final GardenPhoto photo;
}
