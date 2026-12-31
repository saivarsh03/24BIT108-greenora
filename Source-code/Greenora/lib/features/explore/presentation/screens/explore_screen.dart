import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Explore tab for discovering plants, sustainable ideas, and green spaces.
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
    'Balcony',
  ];

  static const List<_ExploreCardData> _items = [
    _ExploreCardData(
      title: 'Monstera Deliciosa',
      category: 'Indoor',
      careLevel: 'Easy • Bright indirect light',
      icon: Icons.park_outlined,
    ),
    _ExploreCardData(
      title: 'Terracotta Jade Plant',
      category: 'Succulents',
      careLevel: 'Beginner • Low water',
      icon: Icons.spa_outlined,
    ),
    _ExploreCardData(
      title: 'Sweet Basil Pot',
      category: 'Herbs',
      careLevel: 'Easy • Full sun',
      icon: Icons.grass_rounded,
    ),
    _ExploreCardData(
      title: 'Trailing String of Pearls',
      category: 'Balcony',
      careLevel: 'Moderate • Warm spot',
      icon: Icons.eco_outlined,
    ),
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.appColors;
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
            'Discover plants suited to your space and light.',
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
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: semantic.peachTint,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Icon(
                        item.icon,
                        size: AppIconSize.lg,
                        color: semantic.terracottaAccent,
                      ),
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
    required this.icon,
  });

  final String title;
  final String category;
  final String careLevel;
  final IconData icon;
}
