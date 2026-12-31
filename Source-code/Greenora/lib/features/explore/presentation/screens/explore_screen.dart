import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/explore/presentation/widgets/garden_explore_card.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/models/garden.dart';
import 'package:material_ui/material_ui.dart';

/// Explore Gardens screen with search, category filters, sorting, favourites,
/// responsive layout, and navigation to garden details.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(exploreProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final state = ref.watch(exploreProvider);
    final notifier = ref.read(exploreProvider.notifier);
    final gardens = ref.watch(filteredGardensProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Gardens'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.gardensMap),
            tooltip: 'Open gardens map',
            icon: const Icon(Icons.map_outlined),
          ),
          PopupMenuButton<GardenSortOption>(
            initialValue: state.sortOption,
            tooltip: 'Sort gardens',
            onSelected: notifier.setSortOption,
            icon: const Icon(Icons.sort_rounded),
            itemBuilder: (context) => [
              for (final option in GardenSortOption.values)
                PopupMenuItem<GardenSortOption>(
                  value: option,
                  child: Row(
                    children: [
                      Icon(
                        state.sortOption == option
                            ? Icons.check_rounded
                            : Icons.sort_rounded,
                        size: AppIconSize.xs,
                        color: state.sortOption == option
                            ? colors.primary
                            : Colors.transparent,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(option.label),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              key: const PageStorageKey<String>('explore_gardens_scroll'),
              padding: AppSpacing.screenPadding,
              children: [
                Text(
                  'Discover organic sanctuaries, herb beds, and community spaces.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),

                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: notifier.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search gardens by name, place, or type...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: state.searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.clearSearch();
                            },
                            tooltip: 'Clear garden search',
                            icon: const Icon(
                              Icons.close_rounded,
                              size: AppIconSize.sm,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Category filters + Favorites toggle
                SingleChildScrollView(
                  key: const PageStorageKey<String>('explore_category_chips'),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        avatar: Icon(
                          state.favoritesOnly
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: AppIconSize.xs,
                          color: state.favoritesOnly
                              ? colors.onPrimaryContainer
                              : colors.primary,
                        ),
                        label: Text('Favorites (${state.favoriteIds.length})'),
                        selected: state.favoritesOnly,
                        onSelected: (_) => notifier.toggleFavoritesOnly(),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: const Text('All'),
                        selected: state.selectedCategory == null,
                        onSelected: (_) => notifier.selectCategory(null),
                      ),
                      for (final category in GardenCategory.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(category.label),
                          selected: state.selectedCategory == category,
                          onSelected: (_) => notifier.selectCategory(category),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Result summary & active sort indicator
                Row(
                  children: [
                    Text(
                      '${gardens.length} ${gardens.length == 1 ? 'garden' : 'gardens'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.swap_vert_rounded,
                      size: AppIconSize.xs,
                      color: semantic.plumAccent,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      state.sortOption.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: semantic.plumAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Garden cards or empty state
                if (gardens.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          Icon(
                            state.favoritesOnly
                                ? Icons.favorite_border_rounded
                                : Icons.search_off_rounded,
                            size: AppIconSize.xl,
                            color: semantic.plumAccent,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            state.favoritesOnly
                                ? 'No favorite gardens match'
                                : 'No gardens found',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Try another search term or reset your active filters.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton.icon(
                            onPressed: () {
                              _searchController.clear();
                              notifier.resetFilters();
                            },
                            icon: const Icon(
                              Icons.refresh_rounded,
                              size: AppIconSize.sm,
                            ),
                            label: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 700) {
                        const spacing = AppSpacing.lg;
                        final columns = constraints.maxWidth >= 1020 ? 3 : 2;
                        final cardWidth =
                            (constraints.maxWidth - spacing * (columns - 1)) /
                                columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final garden in gardens)
                              SizedBox(
                                width: cardWidth,
                                child: GardenExploreCard(
                                  garden: garden,
                                  memberCount: garden.memberCount +
                                      (state.joinedGardenIds.contains(garden.id)
                                          ? 1
                                          : 0),
                                  isFavorite:
                                      state.favoriteIds.contains(garden.id),
                                  isJoined:
                                      state.joinedGardenIds.contains(garden.id),
                                  onToggleFavorite: () =>
                                      notifier.toggleFavorite(garden.id),
                                  onTap: () => context.push(
                                    AppRoutes.gardenDetailPath(garden.id),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          for (final garden in gardens) ...[
                            GardenExploreCard(
                              garden: garden,
                              memberCount: garden.memberCount +
                                  (state.joinedGardenIds.contains(garden.id)
                                      ? 1
                                      : 0),
                              isFavorite: state.favoriteIds.contains(garden.id),
                              isJoined:
                                  state.joinedGardenIds.contains(garden.id),
                              onToggleFavorite: () =>
                                  notifier.toggleFavorite(garden.id),
                              onTap: () => context.push(
                                AppRoutes.gardenDetailPath(garden.id),
                              ),
                            ),
                            if (garden != gardens.last)
                              const SizedBox(height: AppSpacing.lg),
                          ],
                        ],
                      );
                    },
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
