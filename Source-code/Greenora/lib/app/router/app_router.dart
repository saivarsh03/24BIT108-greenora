import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/router/app_transitions.dart';
import 'package:greenora/app/router/greenora_nav_shell.dart';
import 'package:greenora/features/community/presentation/screens/community_screen.dart';
import 'package:greenora/features/community/presentation/screens/create_post_screen.dart';
import 'package:greenora/features/events/presentation/screens/events_screen.dart';
import 'package:greenora/features/explore/presentation/screens/explore_screen.dart';
import 'package:greenora/features/explore/presentation/screens/garden_detail_screen.dart';
import 'package:greenora/features/home/presentation/screens/home_screen.dart';
import 'package:greenora/features/learn/presentation/screens/learn_screen.dart';
import 'package:greenora/features/learn/presentation/screens/learning_topic_detail_screen.dart';
import 'package:greenora/features/maps/presentation/screens/gardens_map_screen.dart';
import 'package:greenora/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:greenora/features/profile/presentation/screens/profile_screen.dart';
import 'package:greenora/features/progress/presentation/screens/my_progress_screen.dart';
import 'package:greenora/features/search/presentation/screens/global_search_screen.dart';
import 'package:greenora/features/tracker/presentation/screens/tasks_screen.dart';
import 'package:material_ui/material_ui.dart';

export 'package:greenora/app/router/app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'homeTab');
final _exploreNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'exploreTab');
final _communityNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'communityTab');
final _learnNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'learnTab');
final _profileNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'profileTab');

/// Application router provider configured with a 5-tab persistent shell and
/// unified smooth fade-slide page transitions on pushed routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return GreenoraNavShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.eventsSegment,
                    name: AppRoutes.eventsName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const EventsScreen(),
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.searchSegment,
                    name: AppRoutes.searchName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const GlobalSearchScreen(),
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.notificationsSegment,
                    name: AppRoutes.notificationsName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const NotificationsScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _exploreNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                name: AppRoutes.exploreName,
                builder: (context, state) => const ExploreScreen(),
                routes: [
                  // Keep static 'map' route before dynamic ':gardenId'.
                  GoRoute(
                    path: AppRoutes.gardensMapSegment,
                    name: AppRoutes.gardensMapName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const GardensMapScreen(),
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.gardenDetailSegment,
                    name: AppRoutes.gardenDetailName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: GardenDetailScreen(
                        gardenId: state.pathParameters['gardenId'] ?? '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _communityNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.community,
                name: AppRoutes.communityName,
                builder: (context, state) => const CommunityScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.createPostSegment,
                    name: AppRoutes.createPostName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const CreatePostScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _learnNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.learn,
                name: AppRoutes.learnName,
                builder: (context, state) => const LearnScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.learningTopicSegment,
                    name: AppRoutes.learningTopicName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: LearningTopicDetailScreen(
                        topicId: state.pathParameters['topicId'] ?? '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.myProgressSegment,
                    name: AppRoutes.myProgressName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const MyProgressScreen(),
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.tasksSegment,
                    name: AppRoutes.tasksName,
                    pageBuilder: (context, state) =>
                        buildGreenoraTransitionPage(
                      key: state.pageKey,
                      child: const TasksScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
