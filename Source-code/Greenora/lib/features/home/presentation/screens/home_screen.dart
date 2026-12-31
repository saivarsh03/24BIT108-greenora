import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/widgets/layout/section_header.dart';
import 'package:greenora/features/home/presentation/widgets/announcements_section.dart';
import 'package:greenora/features/home/presentation/widgets/featured_gardens_section.dart';
import 'package:greenora/features/home/presentation/widgets/home_hero_carousel.dart';
import 'package:greenora/features/home/presentation/widgets/home_quick_actions.dart';
import 'package:greenora/features/home/presentation/widgets/home_stats_grid.dart';
import 'package:greenora/features/home/presentation/widgets/upcoming_events_section.dart';
import 'package:greenora/features/home/providers/home_provider.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive Home dashboard with welcome banner, hero carousel, search,
/// statistics, quick actions, featured gardens, upcoming events, and
/// announcements.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(homeDashboardProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _routeForTabIndex(int index) {
    return switch (index) {
      1 => AppRoutes.explore,
      2 => AppRoutes.community,
      3 => AppRoutes.learn,
      4 => AppRoutes.profile,
      _ => AppRoutes.home,
    };
  }

  void _navigateToTab(int index) {
    context.go(_routeForTabIndex(index));
  }

  void _handleQuickAction(QuickActionItem action) {
    if (action.targetTabIndex != null) {
      _navigateToTab(action.targetTabIndex!);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(action.feedbackMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final dashboardState = ref.watch(homeDashboardProvider);
    final notifier = ref.read(homeDashboardProvider.notifier);

    final query = dashboardState.searchQuery.trim().toLowerCase();

    final filteredGardens = query.isEmpty
        ? HomeSeedData.featuredGardens
        : HomeSeedData.featuredGardens.where((garden) {
            return garden.name.toLowerCase().contains(query) ||
                garden.location.toLowerCase().contains(query) ||
                garden.category.toLowerCase().contains(query);
          }).toList();

    final filteredEvents = query.isEmpty
        ? HomeSeedData.upcomingEvents
        : HomeSeedData.upcomingEvents.where((event) {
            return event.title.toLowerCase().contains(query) ||
                event.location.toLowerCase().contains(query) ||
                event.category.toLowerCase().contains(query);
          }).toList();

    final visibleAnnouncements = HomeSeedData.announcements.where((item) {
      if (dashboardState.dismissedAnnouncementIds.contains(item.id)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.title.toLowerCase().contains(query) ||
          item.message.toLowerCase().contains(query) ||
          item.tag.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: AppRadius.smAll,
              ),
              child: Icon(
                Icons.eco_rounded,
                size: AppIconSize.sm,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.events),
            icon: const Icon(Icons.event_outlined),
            tooltip: 'Activities & Events',
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('You are all caught up!')),
                );
            },
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifications',
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: InkWell(
              onTap: () => _navigateToTab(4),
              customBorder: const CircleBorder(),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: semantic.plumContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: AppIconSize.sm,
                  color: semantic.plumAccent,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              key: const PageStorageKey<String>('home_dashboard_scroll'),
              padding: AppSpacing.screenPadding,
              children: [
                // 1. Welcome message
                Text(
                  'Welcome back, Grower',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppConstants.appTagline,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),

                // 2. Search bar
                TextField(
                  controller: _searchController,
                  onChanged: notifier.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search gardens, events, or announcements...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? IconButton(
                            onPressed: () => _navigateToTab(1),
                            tooltip: 'Filter in Explore',
                            icon: Icon(
                              Icons.tune_rounded,
                              size: AppIconSize.sm,
                              color: semantic.plumAccent,
                            ),
                          )
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.clearSearch();
                            },
                            tooltip: 'Clear search',
                            icon: const Icon(
                              Icons.close_rounded,
                              size: AppIconSize.sm,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 3. Gardening hero carousel
                HomeHeroCarousel(
                  banners: HomeSeedData.heroBanners,
                  activeIndex: dashboardState.activeHeroIndex,
                  onPageChanged: notifier.setHeroIndex,
                  onCtaTap: (banner) => _navigateToTab(banner.targetTabIndex),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 4. Quick actions
                const SectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'Jump straight into your daily gardening flow',
                ),
                const SizedBox(height: AppSpacing.md),
                HomeQuickActions(
                  actions: HomeSeedData.quickActions,
                  onActionTap: _handleQuickAction,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 5. Statistics
                const SectionHeader(
                  title: 'Garden Snapshot',
                  subtitle: 'Your growing progress at a glance',
                ),
                const SizedBox(height: AppSpacing.md),
                const HomeStatsGrid(stats: HomeSeedData.stats),
                const SizedBox(height: AppSpacing.xxl),

                // 6. Featured gardens
                SectionHeader(
                  title: 'Featured Gardens',
                  subtitle: query.isEmpty
                      ? 'Curated warm-toned sanctuaries to inspire you'
                      : '${filteredGardens.length} matching gardens',
                  actionLabel: 'See all',
                  onActionPressed: () => _navigateToTab(1),
                ),
                const SizedBox(height: AppSpacing.md),
                FeaturedGardensSection(
                  gardens: filteredGardens,
                  favoriteIds: dashboardState.favoriteGardenIds,
                  onToggleFavorite: notifier.toggleFavoriteGarden,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 7. Upcoming events
                SectionHeader(
                  title: 'Upcoming Events',
                  subtitle: query.isEmpty
                      ? 'Workshops, swaps, and hands-on sessions'
                      : '${filteredEvents.length} matching events',
                  actionLabel: 'All events',
                  onActionPressed: () => context.push(AppRoutes.events),
                ),
                const SizedBox(height: AppSpacing.md),
                UpcomingEventsSection(
                  events: filteredEvents,
                  rsvpIds: dashboardState.rsvpEventIds,
                  onToggleRsvp: notifier.toggleEventRsvp,
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 8. Announcements
                SectionHeader(
                  title: 'Announcements',
                  subtitle: 'Seasonal care alerts and neighborhood updates',
                  actionLabel: dashboardState.dismissedAnnouncementIds.isEmpty
                      ? null
                      : 'Reset',
                  onActionPressed:
                      dashboardState.dismissedAnnouncementIds.isEmpty
                          ? null
                          : notifier.restoreAnnouncements,
                ),
                const SizedBox(height: AppSpacing.md),
                AnnouncementsSection(
                  announcements: visibleAnnouncements,
                  hasDismissed:
                      dashboardState.dismissedAnnouncementIds.isNotEmpty,
                  onDismiss: notifier.dismissAnnouncement,
                  onRestore: notifier.restoreAnnouncements,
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
