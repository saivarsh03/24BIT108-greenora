# GREENORA Architecture & Navigation

- **APP ID:** 269
- **APP NAME:** GREENORA
- **Package ID:** `com.greenora.greenora`

## Layered Feature-First Structure

| Layer | Directory | Responsibility |
|---|---|---|
| Entry & Bootstrap | `lib/main.dart`, `lib/app/app.dart` | Opens Hive CE boxes, mounts Riverpod `ProviderScope`, binds `MaterialApp.router` and `ThemeMode`. |
| Navigation | `lib/app/router/` | `AppRoutes`, `GoRouter`, `GreenoraNavShell` (`StatefulShellRoute.indexedStack`), and `buildGreenoraTransitionPage`. |
| Theme System | `lib/app/theme/` | Material 3 light/dark `AppTheme`, `AppColors`, `AppSemanticColors`, `AppTypography`, and spacing/radius/icon tokens. |
| Core Reusable Layer | `lib/core/` | Constants (`AppConstants`, `AssetPaths`, `GardenImages`) and shared widgets (`AppImage`, `SectionHeader`, `EmptyStateView`, `showAppSnackBar`). |
| Domain Models | `lib/models/` | Immutable Dart models with `copyWith` and JSON serialization. |
| Services & Local DB | `lib/services/` | `GreenoraLocalDb` (7 Hive CE boxes), storage adapters with `shared_preferences` fallback, `LocationService`, `PhotoPickerService`. |
| Feature Modules | `lib/features/*/` | Feature-scoped `presentation/{screens,widgets}/` and `providers/`. |

## Route Map (`go_router`)

```text
StatefulShellRoute.indexedStack (persistent 5-tab NavigationBar)
├── Branch 0: /home                      (HomeScreen)
│   ├── /home/events                     (EventsScreen — Upcoming / Registered / Completed)
│   ├── /home/search                     (GlobalSearchScreen — Gardens / Learning / Posts)
│   └── /home/notifications              (NotificationsScreen — Persistent read/unread)
├── Branch 1: /explore                   (ExploreScreen)
│   ├── /explore/map                     (GardensMapScreen — OpenStreetMap + Geolocator)
│   └── /explore/:gardenId               (GardenDetailScreen)
├── Branch 2: /community                 (CommunityScreen)
│   └── /community/new                   (CreatePostScreen — Validation + Photo Picker)
├── Branch 3: /learn                     (LearnScreen — 6 Categories)
│   └── /learn/:topicId                  (LearningTopicDetailScreen — Interactive Steps)
└── Branch 4: /profile                   (ProfileScreen)
    ├── /profile/progress                (MyProgressScreen — Charts & Achievements)
    └── /profile/tasks                   (TasksScreen — Full CRUD Pending / Completed)
```

## Offline-First Persistence Strategy

- State notifiers render immediately using clean seed defaults, then asynchronously `hydrate()` persisted records from `GreenoraLocalDb` (Hive CE).
- Every user mutation updates Riverpod state optimistically for instant UI feedback and writes asynchronously to disk in the background.
- If Hive CE boxes are unavailable (such as isolated widget tests), storage adapters fall back gracefully to `shared_preferences`.
