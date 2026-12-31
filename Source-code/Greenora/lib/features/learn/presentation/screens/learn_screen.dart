import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Learn tab with bite-sized plant care lessons and sustainability guides.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final Set<String> _bookmarkedIds = {};

  static const List<_LessonItem> _lessons = [
    _LessonItem(
      id: 'watering_basics',
      title: 'Reading Soil Moisture',
      duration: '4 min read',
      subtitle: 'Avoid overwatering with the simple two-inch check.',
      icon: Icons.water_drop_outlined,
    ),
    _LessonItem(
      id: 'light_guide',
      title: 'Understanding Window Light',
      duration: '5 min read',
      subtitle: 'Match north, east, south, and west light to your plants.',
      icon: Icons.light_mode_outlined,
    ),
    _LessonItem(
      id: 'compost_101',
      title: 'Apartment Composting Basics',
      duration: '6 min read',
      subtitle: 'Turn kitchen scraps into nutrient-rich potting soil.',
      icon: Icons.recycling_rounded,
    ),
  ];

  void _toggleBookmark(String id) {
    setState(() {
      if (_bookmarkedIds.contains(id)) {
        _bookmarkedIds.remove(id);
      } else {
        _bookmarkedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learn'),
      ),
      body: ListView(
        key: const PageStorageKey<String>('learn_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Text(
            'Build confident plant-care habits one guide at a time.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final lesson in _lessons) ...[
            Card(
              child: ListTile(
                contentPadding: AppSpacing.compactCardPadding,
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: semantic.plumContainer,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(
                    lesson.icon,
                    size: AppIconSize.md,
                    color: semantic.plumAccent,
                  ),
                ),
                title: Text(lesson.title, style: theme.textTheme.titleMedium),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lesson.subtitle, style: theme.textTheme.bodySmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        lesson.duration,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.terracottaAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing: IconButton(
                  onPressed: () => _toggleBookmark(lesson.id),
                  tooltip: _bookmarkedIds.contains(lesson.id)
                      ? 'Remove bookmark'
                      : 'Bookmark guide',
                  icon: Icon(
                    _bookmarkedIds.contains(lesson.id)
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: _bookmarkedIds.contains(lesson.id)
                        ? colors.primary
                        : colors.outline,
                  ),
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

class _LessonItem {
  const _LessonItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String duration;
  final String subtitle;
  final IconData icon;
}
