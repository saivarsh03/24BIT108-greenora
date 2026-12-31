# GREENORA

- **APP ID:** 269
- **APP NAME:** GREENORA
- **Package ID:** `com.greenora.greenora`
- **Version:** `1.0.0+1`
- **Framework:** Flutter `3.50.3` / Dart `3.14.3` (Material 3)

**GREENORA** is an offline-first urban gardening, community, and plant-care companion built with Flutter. It brings garden discovery, interactive mapping, a social community feed, step-by-step learning guides, event registration, task management, and progress analytics together in a cohesive warm Material 3 design (light and dark modes).

---

## Features

- **Home Dashboard:** Welcome header, live search, swipeable gardening hero carousel, quick actions, responsive KPI statistics, featured gardens, upcoming events, and dismissible seasonal announcements.
- **Explore Gardens & Details:** Searchable, filterable, and sortable garden cards with live member counts, favorites, and detailed garden views featuring photo galleries (fullscreen swipe viewer), facilities, activities, member avatar stacks, Join/Leave sync, OpenStreetMap preview, copy-address, and external directions.
- **Interactive Gardens Map:** Full-screen `flutter_map` + OpenStreetMap view with labelled sample coordinates, category filter chips, zoom controls, reset view, marker preview cards, and `geolocator` current-location support with runtime permission handling.
- **Community Feed & Post Creation:** Social feed with pinned official announcements, author avatars, dates, 16:9 photos, category filters, optimistic like/unlike toggles, comment viewing/creation/deletion bottom sheets, and a dedicated Create Post form with validation, gallery/camera photo picker, image preview, publish, and discard confirmation.
- **Learning Hub & Progress Tracking:** Six structured categories (*Beginner Gardening*, *Organic Gardening*, *Composting*, *Plant Care*, *Water Management*, *Sustainable Gardening*), search, bookmarks, interactive step-by-step lessons, live completion percentages, and automatic topic completion.
- **Activities & Events:** Separated *Upcoming*, *Registered*, and *Completed* tabs with shared category filters, confirmation dialogs for registration/cancellation, live spot updates, and local persistence.
- **My Progress Dashboard:** Live aggregated radial progress ring, KPI statistic tiles, 7-day weekly activity bar chart, pillar breakdown bars, and six dynamically unlocked achievement badges.
- **Gardening Tasks Manager:** Full CRUD task tracker with *Pending* and *Completed* tabs, titles, descriptions, categories, due dates, overdue highlights, edit sheet, and delete confirmation.
- **User Profile:** Editable display name, bio, location, and garden style with gallery/camera profile photo selection, joined and saved gardens, learning history, recent activity history, and dark/light theme preference toggle.
- **Unified Search & Notification Center:** Cross-domain search across gardens, learning topics, and community posts, plus an in-app notification center with an unread badge, category filters, mark-read toggles, and *Mark all read*.
- **Offline-First Local Database:** Powered by `hive_ce` / `hive_ce_flutter` (with `shared_preferences` fallback) across 7 named boxes persisting profile, avatar, joined/saved gardens, user posts, likes, comments, learning progress, bookmarks, tasks, event registrations, notification read status, and theme mode.
- **Material 3 Light & Dark Themes:** Custom botanical editorial palette built around Terracotta (`#C8795B`), Dusty Peach (`#E8C9B5`), Warm Cream (`#F7F0E6`), Muted Plum (`#766477`), Dark Cocoa (`#493B36`), and White (`#FFFFFF`), with responsive layouts verified across phone (`360×640`, `390×844`) and tablet (`1024×900`) viewports.

---

## End Users

| User Group | How GREENORA Helps |
|---|---|
| **Beginner & Urban Gardeners** | Start potted or balcony gardens confidently with step-by-step lessons, simple care checklists, and curated starter guides. |
| **Community Garden Members** | Discover neighborhood gardens on the map, join/leave plots, share harvest photos, swap seeds/cuttings, and RSVP for workshops. |
| **Home Composters & Eco-Conscious Growers** | Learn organic soil care, 3:1 composting ratios, rainwater management, and pollinator-friendly sustainable practices. |
| **Garden Hosts & Organizers** | Share announcements, track event capacity and registrations, highlight garden facilities/activities, and engage local members. |
| **Everyday Busy Plant Owners** | Stay on top of watering, pruning, and repotting with due dates, overdue indicators, reminders, and quick progress snapshots. |

---

## Workflow (Technical)

### 1. Architecture Overview

GREENORA uses a **feature-first modular architecture** with strict separation between UI presentation, reactive state (`flutter_riverpod`), immutable domain models, and storage/platform services.

```mermaid
flowchart TD
    Main["main.dart<br/>WidgetsFlutterBinding + GreenoraLocalDb.init()"] --> Scope["ProviderScope<br/>(Riverpod Root)"]
    Scope --> App["GreenoraApp<br/>MaterialApp.router + AppTheme (Light/Dark)"]
    App --> Router["GoRouter (appRouterProvider)<br/>StatefulShellRoute.indexedStack (5 Tabs)"]

    Router --> Home["Home Branch<br/>/home, /home/events, /home/search, /home/notifications"]
    Router --> Explore["Explore Branch<br/>/explore, /explore/map, /explore/:gardenId"]
    Router --> Community["Community Branch<br/>/community, /community/new"]
    Router --> Learn["Learn Branch<br/>/learn, /learn/:topicId"]
    Router --> Profile["Profile Branch<br/>/profile, /profile/progress, /profile/tasks"]

    Home & Explore & Community & Learn & Profile --> Providers["Feature Notifiers & Derived Providers<br/>(Optimistic UI + Async Hydration)"]
    Providers --> Services["Service Layer<br/>Storage Adapters, LocationService, PhotoPickerService"]
    Services --> LocalDB["Hive CE Local DB (7 Named Boxes)<br/>+ shared_preferences Fallback"]
    Services --> Platform["Platform Plugins<br/>flutter_map / geolocator / image_picker / url_launcher"]
```

### 2. Application Startup & Request Lifecycle

1. **Bootstrap (`lib/main.dart`):** Calls `WidgetsFlutterBinding.ensureInitialized()`, initializes `GreenoraLocalDb.instance.init()` to open all 7 Hive CE boxes, and mounts `GreenoraApp` inside Riverpod's `ProviderScope`.
2. **Theme & Router Wiring (`lib/app/app.dart`):** Watches `themeModeProvider` (persisted in `greenora_settings_box`) and `appRouterProvider` (`go_router` with `StatefulShellRoute.indexedStack` and dedicated `GlobalKey<NavigatorState>` per tab branch to preserve scroll offset and nested route stacks).
3. **Hydration & Seed Merging:** Feature notifiers (`ExploreNotifier`, `CommunityNotifier`, `LearnNotifier`, `EventsNotifier`, `TasksManagerNotifier`, `ProfileNotifier`, `NotificationsNotifier`) render immediately with clean seed defaults and run asynchronous `hydrate()` calls to merge persisted user records without blocking first paint.
4. **Optimistic State Mutation:** User actions (liking posts, adding/deleting comments, registering for events, checking lesson steps, completing tasks, toggling favorites, joining gardens, editing profile) update Riverpod state immediately for responsive UI feedback and persist asynchronously to Hive CE in the background.
5. **Cross-Feature Aggregation:** Derived providers such as `progressSummaryProvider` watch `exploreProvider`, `learnProvider`, `eventsProvider`, and `tasksManagerProvider` so KPI tiles, progress rings, charts, achievement badges, and Profile activity history stay automatically synchronized.
6. **External & Device Integrations:**
   - **Maps & Location:** `GardensMapScreen` renders OpenStreetMap tiles via `flutter_map` (`latlong2`). `LocationService` (`geolocator`) checks services/permissions lazily on demand and degrades gracefully to labelled sample coordinates when denied or unavailable.
   - **Media & Images:** `AppImage` handles bundled royalty-free assets with smooth fade-in placeholders, `CachedNetworkImage` disk/memory caching for optional remote URLs, and branded gradient fallbacks. User-selected photos flow through `PhotoPickerService` (`image_picker`) as cross-platform `Uint8List` bytes stored in base64 inside Hive CE.
   - **Navigation Transitions & Feedback:** Pushed routes use `buildGreenoraTransitionPage` (220ms fade + upward slide), empty views share `EmptyStateView`, and user feedback uses floating `showAppSnackBar`.

### 3. Local Database Schema (`GreenoraLocalDb` / Hive CE)

| Box Name | Stored Keys / Content |
|---|---|
| `greenora_profile_box` | `user_profile` (display name, bio, location, garden style, avatar bytes) |
| `greenora_gardens_box` | `favorite_garden_ids`, `joined_garden_ids` |
| `greenora_community_box` | `user_created_posts` (with photo bytes), `liked_post_ids`, `comments_by_post` |
| `greenora_learning_box` | `completed_topic_ids`, `completed_steps_by_topic`, `bookmarked_topic_ids` |
| `greenora_tasks_box` | `gardening_tasks` (full CRUD JSON list) |
| `greenora_events_box` | `registered_event_ids` |
| `greenora_settings_box` | `theme_mode`, `read_notification_ids`, `schema_version` (`1`) |

### 4. Repository Layout

```text
greenora-app/
├── README.md                  # Repository overview (this file)
├── CHANGELOG.md               # Release notes (v1.0.0+1)
├── IMPLEMENTATION_PLAN.md     # Milestone-based architecture plan
├── apk/                       # Built release APK & AAB artifacts
└── Source-code/Greenora/      # Flutter application source
    ├── assets/                # Curated offline images, icons, illustrations
    ├── lib/
    │   ├── main.dart          # Bootstrap & Hive initialization
    │   ├── app/               # Root widget, GoRouter config, Material 3 themes
    │   ├── core/              # Constants, asset registry, reusable widgets
    │   ├── models/            # Immutable domain models + JSON serialization
    │   ├── services/          # Hive CE DB, storage adapters, location, photo picker
    │   └── features/          # Feature-first modules (screens, widgets, providers)
    └── test/                  # Unit, service persistence, widget & overflow tests
```

### 5. Build, Test & Run Commands

```bash
cd Source-code/Greenora

# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run all unit, widget, persistence & responsive overflow tests (50/50)
flutter test

# Run on web or connected device
flutter run -d chrome

# Build Android release artifacts (requires JDK 17+ / 21 & Android SDK)
flutter build apk --release
flutter build appbundle --release
```

### 6. Release Artifacts & Verification

- **APK:** `apk/greenora-v1.0.0+1.apk` (`63.59 MB`)
- **AAB:** `apk/greenora-v1.0.0+1.aab` (`62.40 MB`)
- **Static Analysis:** `flutter analyze` — `0 issues`
- **Tests:** `flutter test` — `50/50 passed`
- **Web Build:** `flutter build web --no-pub` — passed (Wasm dry run succeeded)

### 7. Current Limitations

- **Offline-Only Storage:** No remote cloud backend or multi-device sync is connected yet; all user records persist locally via Hive CE.
- **Public Map Tiles:** `flutter_map` uses OpenStreetMap public tile servers for development; configure a dedicated tile provider before large-scale production traffic.
- **Android Release Signing:** `build.gradle.kts` uses debug signing keys for local release testing; configure a release keystore and `key.properties` before Play Store distribution.
