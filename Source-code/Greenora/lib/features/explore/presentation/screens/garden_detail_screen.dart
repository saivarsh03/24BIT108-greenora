import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/layout/section_header.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/features/explore/presentation/widgets/garden_gallery_section.dart';
import 'package:greenora/features/explore/presentation/widgets/garden_map_preview.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Detailed garden view with cover photo, gallery, description, address,
/// facilities, activities, members, join/leave action, map preview, and
/// directions.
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
    final visibleMembers = [
      if (isJoined) 'You',
      ...garden.sampleMembers,
    ];

    void handleToggleJoin() {
      notifier.toggleJoinGarden(garden.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isJoined
                  ? 'You left ${garden.name}.'
                  : 'Welcome to ${garden.name}!',
            ),
          ),
        );
    }

    Future<void> handleCopyAddress() async {
      await Clipboard.setData(ClipboardData(text: garden.address));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Address copied to clipboard.')),
          );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(garden.name),
        actions: [
          IconButton(
            onPressed: () => notifier.toggleFavorite(garden.id),
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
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
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              key: PageStorageKey<String>('garden_detail_${garden.id}'),
              padding: AppSpacing.screenPadding,
              children: [
                // 1. Cover photo with category, rating & joined badges
                ClipRRect(
                  borderRadius: AppRadius.xlAll,
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: AppImage(
                          assetPath: garden.imageAsset,
                          semanticLabel: garden.semanticLabel,
                          fallbackIcon: garden.fallbackIcon,
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.md,
                        bottom: AppSpacing.md,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLowest
                                    .withValues(alpha: 0.94),
                                borderRadius: AppRadius.pillAll,
                              ),
                              child: Text(
                                garden.category.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            if (isJoined) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: semantic.plumAccent,
                                  borderRadius: AppRadius.pillAll,
                                ),
                                child: Text(
                                  'Member',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Positioned(
                        right: AppSpacing.md,
                        bottom: AppSpacing.md,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLowest
                                .withValues(alpha: 0.94),
                            borderRadius: AppRadius.pillAll,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: AppIconSize.xs,
                                color: semantic.warning,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Text(
                                garden.rating.toStringAsFixed(1),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Title & location line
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

                // 2. Photo Gallery
                SectionHeader(
                  title: 'Gallery',
                  subtitle: '${garden.galleryAssets.length} photos • Tap to view',
                ),
                const SizedBox(height: AppSpacing.md),
                GardenGallerySection(
                  images: garden.galleryAssets,
                  gardenName: garden.name,
                  fallbackIcon: garden.fallbackIcon,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 3. Description & Opening Hours
                const SectionHeader(title: 'About this Garden'),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  garden.description,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.schedule_rounded,
                          color: semantic.terracottaAccent,
                        ),
                        title: const Text('Opening Hours'),
                        subtitle: Text(garden.openingHours),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.person_outline_rounded,
                          color: semantic.plumAccent,
                        ),
                        title: const Text('Garden Host'),
                        subtitle: Text(garden.organizer),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 4. Facilities
                const SectionHeader(
                  title: 'Facilities',
                  subtitle: 'Amenities available to visitors and members',
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final facility in garden.facilities)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                facility.icon,
                                size: AppIconSize.sm,
                                color: semantic.terracottaAccent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                facility.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 5. Activities
                const SectionHeader(
                  title: 'Activities',
                  subtitle: 'Recurring gatherings and hands-on workshops',
                ),
                const SizedBox(height: AppSpacing.md),
                for (final activity in garden.activities) ...[
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: semantic.plumContainer,
                              borderRadius: AppRadius.mdAll,
                            ),
                            child: Icon(
                              activity.icon,
                              size: AppIconSize.sm,
                              color: semantic.plumAccent,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activity.title,
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  activity.schedule,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: semantic.terracottaAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  activity.description,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (activity != garden.activities.last)
                    const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.xxl),

                // 6. Members
                SectionHeader(
                  title: 'Members',
                  subtitle: '$memberCount active growers in this garden',
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _MemberAvatarStack(
                              members: visibleMembers,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                '$memberCount members',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final member in visibleMembers)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(member),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 7. Address, Map Preview & Directions
                const SectionHeader(
                  title: 'Location & Directions',
                  subtitle: 'Explore the neighborhood map or launch directions',
                ),
                const SizedBox(height: AppSpacing.md),
                GardenMapPreview(
                  gardenName: garden.name,
                  address: garden.address,
                  latitude: garden.latitude,
                  longitude: garden.longitude,
                  onCopyAddress: handleCopyAddress,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 8. Join / Leave action
                SizedBox(
                  width: double.infinity,
                  child: isJoined
                      ? OutlinedButton.icon(
                          onPressed: handleToggleJoin,
                          icon: Icon(
                            Icons.logout_rounded,
                            size: AppIconSize.sm,
                            color: semantic.plumAccent,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: semantic.plumAccent),
                            foregroundColor: semantic.plumAccent,
                          ),
                          label: const Text('Leave Garden'),
                        )
                      : FilledButton.icon(
                          onPressed: handleToggleJoin,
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

class _MemberAvatarStack extends StatelessWidget {
  const _MemberAvatarStack({required this.members});

  final List<String> members;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;
    final display = members.take(4).toList();
    const overlap = 24.0;
    final totalWidth = 36.0 + (display.length - 1) * overlap;

    return SizedBox(
      width: totalWidth,
      height: 36,
      child: Stack(
        children: [
          for (var i = 0; i < display.length; i++)
            Positioned(
              left: i * overlap,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: i.isEven
                    ? semantic.terracottaContainer
                    : semantic.plumContainer,
                child: Text(
                  display[i].isNotEmpty ? display[i][0].toUpperCase() : 'G',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: i.isEven
                            ? semantic.cocoaInk
                            : semantic.plumAccent,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
