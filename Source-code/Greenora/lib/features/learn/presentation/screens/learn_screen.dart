import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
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
      photo: GardenImages.watering,
    ),
    _LessonItem(
      id: 'planting_guide',
      title: 'Potting Young Seedlings',
      duration: '5 min read',
      subtitle: 'Transplant herbs and flowers gently into terracotta.',
      photo: GardenImages.planting,
    ),
    _LessonItem(
      id: 'compost_101',
      title: 'Apartment Composting Basics',
      duration: '6 min read',
      subtitle: 'Turn kitchen scraps into nutrient-rich potting soil.',
      photo: GardenImages.composting,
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
                leading: AppImage(
                  assetPath: lesson.photo.assetPath,
                  width: 60,
                  height: 60,
                  cacheWidth: 200,
                  borderRadius: AppRadius.mdAll,
                  semanticLabel: lesson.photo.semanticLabel,
                  fallbackIcon: lesson.photo.fallbackIcon,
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
    required this.photo,
  });

  final String id;
  final String title;
  final String duration;
  final String subtitle;
  final GardenPhoto photo;
}
