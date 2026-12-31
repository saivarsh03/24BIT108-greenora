import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Detail view for a single garden navigated from Explore Gardens.
class GardenDetailScreen extends ConsumerWidget {
  const GardenDetailScreen({
    required this.gardenId,
    super.key,
  });

  final String gardenId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garden = findGardenById(gardenId);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    if (garden == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Garden Details')),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.park_outlined,
                  size: AppIconSize.hero,
                  color: semantic.plumAccent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Garden not found',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'This garden listing may have moved or been removed.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back to Explore'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final state = ref.watch(exploreProvider);
    final notifier = ref.read(exploreProvider.notifier);
    final isFavorite = state.favoriteIds.contains(garden.id);
    final isJoined = state.joinedGardenIds.contains(garden.id);
    final memberCount = garden.memberCount + (isJoined ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(garden.name),
        actions: [
          IconButton(
            onPressed: () => notifier.toggleFavorite(garden.id),
            tooltip:
                isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? colors.primary : colors.onSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.xlAll,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: AppImage(
                      assetPath: garden.imageAsset,
                      semanticLabel: garden.semanticLabel,
                      fallbackIcon: garden.fallbackIcon,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        garden.category.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: AppIconSize.sm,
                          color: semantic.warning,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          garden.rating.toStringAsFixed(1),
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  garden.name,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: AppIconSize.sm,
                      color: semantic.terracottaAccent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        garden.location,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: _DetailStatTile(
                        icon: Icons.groups_rounded,
                        label: 'Members',
                        value: '$memberCount',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _DetailStatTile(
                        icon: Icons.person_outline_rounded,
                        label: 'Host',
                        value: garden.organizer,
                        usePlumAccent: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'About this Garden',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  garden.description,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.schedule_rounded,
                      color: semantic.terracottaAccent,
                    ),
                    title: const Text('Opening Hours'),
                    subtitle: Text(garden.openingHours),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Highlights',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final highlight in garden.highlights)
                      Chip(
                        avatar: Icon(
                          Icons.eco_outlined,
                          size: AppIconSize.xs,
                          color: semantic.terracottaAccent,
                        ),
                        label: Text(highlight),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  width: double.infinity,
                  child: isJoined
                      ? OutlinedButton.icon(
                          onPressed: () =>
                              notifier.toggleJoinGarden(garden.id),
                          icon: Icon(
                            Icons.check_circle_rounded,
                            size: AppIconSize.sm,
                            color: semantic.plumAccent,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: semantic.plumAccent),
                            foregroundColor: semantic.plumAccent,
                          ),
                          label: const Text('Joined Garden'),
                        )
                      : FilledButton.icon(
                          onPressed: () =>
                              notifier.toggleJoinGarden(garden.id),
                          icon: const Icon(
                            Icons.group_add_rounded,
                            size: AppIconSize.sm,
                          ),
                          label: const Text('Join Garden'),
                        ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailStatTile extends StatelessWidget {
  const _DetailStatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.usePlumAccent = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool usePlumAccent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.appColors;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: usePlumAccent
                    ? semantic.plumContainer
                    : semantic.peachTint,
                borderRadius: AppRadius.smAll,
              ),
              child: Icon(
                icon,
                size: AppIconSize.sm,
                color: usePlumAccent
                    ? semantic.plumAccent
                    : semantic.terracottaAccent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelSmall),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
