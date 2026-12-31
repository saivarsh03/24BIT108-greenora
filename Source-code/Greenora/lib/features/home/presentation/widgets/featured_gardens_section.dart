import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive Featured Gardens section (carousel on mobile, grid on wide views).
class FeaturedGardensSection extends StatelessWidget {
  const FeaturedGardensSection({
    required this.gardens,
    required this.favoriteIds,
    required this.onToggleFavorite,
    super.key,
  });

  final List<FeaturedGarden> gardens;
  final Set<String> favoriteIds;
  final ValueChanged<String> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    if (gardens.isEmpty) {
      return const _EmptyFilterHint(
        message: 'No featured gardens match your search.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 680) {
          final columns = constraints.maxWidth >= 960 ? 3 : 2;
          const spacing = AppSpacing.lg;
          final cardWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final garden in gardens)
                SizedBox(
                  width: cardWidth,
                  child: _GardenCard(
                    garden: garden,
                    isFavorite: favoriteIds.contains(garden.id),
                    onToggleFavorite: () => onToggleFavorite(garden.id),
                  ),
                ),
            ],
          );
        }

        return SizedBox(
          height: 256,
          child: ListView.separated(
            key: const PageStorageKey<String>('featured_gardens_carousel'),
            scrollDirection: Axis.horizontal,
            itemCount: gardens.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final garden = gardens[index];
              return SizedBox(
                width: 264,
                child: _GardenCard(
                  garden: garden,
                  isFavorite: favoriteIds.contains(garden.id),
                  onToggleFavorite: () => onToggleFavorite(garden.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _GardenCard extends StatelessWidget {
  const _GardenCard({
    required this.garden,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final FeaturedGarden garden;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 140,
                width: double.infinity,
                child: AppImage(
                  assetPath: garden.imageAsset,
                  semanticLabel: garden.name,
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest.withValues(alpha: 0.92),
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    garden.category,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: IconButton(
                  onPressed: onToggleFavorite,
                  tooltip: isFavorite
                      ? 'Remove ${garden.name} from favorites'
                      : 'Favorite ${garden.name}',
                  style: IconButton.styleFrom(
                    backgroundColor:
                        colors.surfaceContainerLowest.withValues(alpha: 0.9),
                    minimumSize: const Size(38, 38),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: AppIconSize.sm,
                    color: isFavorite ? colors.primary : colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: AppSpacing.compactCardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  garden.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  garden.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.eco_outlined,
                      size: AppIconSize.xs,
                      color: semantic.terracottaAccent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${garden.plantCount} plants',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.star_rounded,
                      size: AppIconSize.xs,
                      color: semantic.warning,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      garden.rating.toStringAsFixed(1),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyFilterHint extends StatelessWidget {
  const _EmptyFilterHint({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
