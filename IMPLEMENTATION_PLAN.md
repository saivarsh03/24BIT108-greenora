# Greenora — Milestone-Based Implementation Plan

> **Status:** Draft — awaiting approval before implementation begins.  
> **Project Root:** `Source-code/Greenora/` (Flutter `3.50.3` / Dart `3.14.3` / `material_ui: ^1.1.0`)  
> **State Management:** `flutter_riverpod` (`^3.5.0`)  
> **Routing:** `go_router` (`^18.2.1`)  
> **Scope Baseline:** Plant-care, urban gardening & sustainable-living companion app (adjust any domain labels below if your Greenora requirements differ).

---

## 1. Architecture Overview

Greenora follows a **feature-first modular architecture** with strict separation between UI, state providers, domain models, and storage/services.

```text
Source-code/Greenora/lib/
├── main.dart                     # Bootstrap & ProviderScope
├── app/
│   ├── app.dart                  # MaterialApp.router, theme mode, localization hooks
│   ├── router/                   # AppRoutes, GoRouter, redirect guards, ShellRoute
│   └── theme/                    # AppColors, AppTypography, AppTheme (light & dark)
├── core/
│   ├── constants/                # AppConstants, spacing, radii, asset paths
│   ├── errors/                   # AppException / Failure types
│   ├── extensions/               # BuildContext, DateTime, String helpers
│   ├── utils/                    # Formatters, validators, image & location helpers
│   └── widgets/                  # Reusable UI primitives
├── models/                       # Immutable domain models (fromJson/toJson/copyWith)
├── services/
│   ├── local/                    # LocalStorageService, SeedDataService, ImageStorageService
│   ├── location/                 # LocationService, permission & distance helpers
│   └── remote/                   # ApiClient abstraction (future backend swap-in)
└── features/
    ├── onboarding/               # First-run welcome & preferences
    ├── home/                     # Dashboard, due tasks, quick actions, tips
    ├── explore/                  # Searchable plant & eco guide catalog + details
    ├── tracker/                  # My garden plants, care schedule, photo logs
    ├── maps/                     # Nearby nurseries, community gardens & eco hubs
    └── profile/                  # Settings, theme, units, data backup/reset
```

---

## 2. Screens & Key UI States

Every screen will handle **loading**, **empty**, **error**, and **populated** states consistently using shared widgets from `lib/core/widgets/`.

| # | Screen | Route | Primary Purpose | Key Reusable Components |
|---|---|---|---|---|
| 1 | **Onboarding** | `/onboarding` | 3-page intro covering plant care, tracking, and eco map discovery; optional starter preference selection. | `OnboardingSlide`, `PageIndicator`, `PrimaryButton` |
| 2 | **Home Dashboard** | `/home` | Greeting, today's care summary, due/overdue task list with one-tap complete, featured seasonal tip, quick-add FAB. | `AppCard`, `SectionHeader`, `StatTile`, `TaskTile`, `EmptyStateView` |
| 3 | **Explore Catalog** | `/explore` | Search bar, category & difficulty filter chips, grid/list of plants and sustainability guides, bookmark toggle. | `SearchField`, `FilterChipBar`, `PlantCard`, `AsyncValueView` |
| 4 | **Plant / Guide Detail** | `/explore/:itemId` | Hero image, care metrics (light, water, humidity, difficulty), step-by-step care guide, bookmark & "Add to My Garden" action. | `HeroImageHeader`, `MetricBadge`, `SectionHeader`, `PrimaryButton` |
| 5 | **Tracker (My Garden & Schedule)** | `/tracker` | Segmented tabs for **My Plants** and **Care Tasks**; filter by Upcoming / Overdue / Completed; add plant or task. | `SegmentedTabs`, `GardenPlantCard`, `TaskTile`, `StatusChip` |
| 6 | **Add / Edit Garden Plant** | `/tracker/plant/new` & `/tracker/plant/:plantId/edit` | Form for name, species link, room/location, watering/fertilizing interval, photo attachment (camera/gallery), notes. | `ImagePickerField`, `IntervalPicker`, `ValidatedTextField` |
| 7 | **Garden Plant Detail & Care Log** | `/tracker/plant/:plantId` | Plant photo header, care streak, next due dates, timeline of logged actions (water, mist, prune, fertilize, repot) with photos. | `CareTimelineItem`, `PhotoThumbnailGrid`, `QuickLogBar` |
| 8 | **Eco Map** | `/map` | Interactive map showing nearby nurseries, community gardens, composting/recycling hubs, and parks; category filter chips; recenter button; search/list toggle. | `MapFilterBar`, `LocationMarker`, `LocationPreviewSheet`, `MapErrorFallback` |
| 9 | **Eco Location Detail** | `/map/:locationId` | Location photo, distance, opening hours, categories/tags, description, save/favorite toggle, "Open Directions" action. | `HeroImageHeader`, `TagWrap`, `InfoRow`, `PrimaryButton` |
| 10 | **Profile & Settings** | `/profile` | User display name/avatar, garden stats summary, saved bookmarks count, Theme Mode (System/Light/Dark), notification toggle placeholder, measurement units, export/reset local data, app info. | `SettingsSection`, `SettingsTile`, `ConfirmDialog` |

> **Design Note:** To keep the bottom navigation compact and thumb-friendly, the shell uses **5 tabs**: `Home`, `Explore`, `Tracker`, `Map`, and `Profile`.

---

## 3. Navigation Architecture (`go_router`)

### Route Tree

```text
/onboarding                         (standalone, shown when onboardingComplete == false)

StatefulShellRoute.indexedStack     (persistent bottom NavigationBar)
├── Branch 0: /home                 (HomeScreen)
├── Branch 1: /explore              (ExploreScreen)
│   └── :itemId                     (ExploreDetailScreen)
├── Branch 2: /tracker              (TrackerScreen)
│   ├── plant/new                   (AddEditPlantScreen — create mode)
│   ├── plant/:plantId              (PlantDetailScreen)
│   │   └── edit                    (AddEditPlantScreen — edit mode)
│   └── task/new                    (AddTaskModal/Screen)
├── Branch 3: /map                  (EcoMapScreen)
│   └── :locationId                 (EcoLocationDetailScreen)
└── Branch 4: /profile              (ProfileScreen)
```

### Routing Rules & Guards

- **Centralized Route Constants:** All route names and path builders live in `lib/app/router/app_routes.dart` (no raw path strings in widgets).
- **Onboarding Redirect:** `GoRouter.redirect` checks `onboardingCompleteProvider`. First-time launches redirect to `/onboarding`; completing onboarding persists the flag and navigates via `context.go(AppRoutes.home)`.
- **Tab State Preservation:** `StatefulShellRoute.indexedStack` preserves scroll position, search text, and nested stack inside each tab.
- **Deep Linking & Invalid IDs:** Detail routes resolve IDs against providers and render a graceful `NotFoundView` (with a button back to the parent list) if an ID does not exist.
- **Back Navigation:** Standard Android/system back pops nested routes first, then returns to the Home branch before exiting.
- **Transitions:** Consistent subtle fade/slide transitions on detail pushes; modal sheet or slide-up presentation for add/edit forms.
- **Router Provider:** `appRouterProvider` stays reactive to onboarding state via a `Listenable` / Riverpod refresh adapter so `GoRouter` is never rebuilt from scratch unnecessarily.

---

## 4. Data Models (`lib/models/`)

All models are **immutable Dart classes** with `const` constructors, `copyWith`, `fromJson`/`toJson`, value equality (`==` / `hashCode`), and lightweight `dart:convert` compatibility (no mandatory codegen bottleneck, keeping builds fast and transparent).

| Model | Key Fields | Notes |
|---|---|---|
| `PlantGuide` | `id`, `name`, `scientificName`, `category`, `difficulty`, `lightLevel`, `wateringIntervalDays`, `humidity`, `temperatureRange`, `petSafe`, `description`, `careSteps`, `imageAssetOrUrl`, `tags` | Catalog & Explore items (read-only seed/API data). |
| `GardenPlant` | `id`, `guideId?`, `nickname`, `speciesName`, `room`, `acquiredAt`, `wateringIntervalDays`, `fertilizingIntervalDays`, `lastWateredAt?`, `lastFertilizedAt?`, `photoPath?`, `notes`, `isArchived` | User's own tracked plants; derives `nextWateringDue`, `isOverdue`, `daysUntilWater`. |
| `CareTask` | `id`, `plantId`, `plantName`, `type` (`water`/`fertilize`/`mist`/`prune`/`repot`/`custom`), `title`, `dueDate`, `isCompleted`, `completedAt?`, `notes?`, `recurrenceDays?` | Powers Home "Today" list and Tracker schedule. |
| `CareLogEntry` | `id`, `plantId`, `type`, `timestamp`, `notes?`, `photoPath?` | Historical timeline entries created automatically when completing a task or logging manually. |
| `EcoLocation` | `id`, `name`, `type` (`nursery`/`communityGarden`/`compostHub`/`park`/`ecoStore`), `latitude`, `longitude`, `address`, `description`, `openingHours`, `phone?`, `website?`, `imageAssetOrUrl?`, `tags`, `rating?` | Displayed as map pins & filterable list items. |
| `UserPreferences` | `displayName`, `avatarPath?`, `onboardingComplete`, `themeMode`, `useMetricUnits`, `notificationsEnabled`, `defaultMapCategory?` | Stored via `shared_preferences`. |
| `AppDataBundle` | `schemaVersion`, `exportedAt`, `plants`, `tasks`, `logs`, `bookmarkedGuideIds`, `favoriteLocationIds`, `preferences` | Envelope used for schema migration and JSON export/import. |

### Shared Enums

- `PlantCategory`: `indoor`, `succulent`, `herb`, `flowering`, `foliage`, `vegetable`
- `DifficultyLevel`: `beginner`, `intermediate`, `advanced`
- `LightLevel`: `low`, `medium`, `brightIndirect`, `fullSun`
- `CareTaskType`: `water`, `fertilize`, `mist`, `prune`, `repot`, `custom`
- `EcoLocationType`: `nursery`, `communityGarden`, `compostHub`, `park`, `ecoStore`
- `ThemePreference`: `system`, `light`, `dark`

---

## 5. Local Storage & Persistence (`lib/services/local/`)

### Strategy

Greenora is designed **offline-first** with clean repository interfaces so a remote backend (REST/Firebase/Supabase) can be added later without refactoring UI screens.

| Layer | Technology | What It Stores |
|---|---|---|
| **Preferences & Flags** | `shared_preferences` (already installed) | `onboarding_complete`, `theme_mode`, `use_metric_units`, `display_name`, `notifications_enabled`, `storage_schema_version`. |
| **Structured Local Records** | JSON file store in app documents dir (`path_provider`, already installed transitively — make direct dep when implementing) | `garden_plants.json`, `care_tasks.json`, `care_logs.json`, `bookmarks.json`, `favorite_locations.json`. |
| **Local Images** | App documents dir `greenora_media/` | User-captured/selected plant and care-log photos, referenced by relative filename (so paths survive OS container moves). |
| **Seed Data** | Bundled Dart/JSON seed service (`SeedDataService`) | 12–16 curated `PlantGuide` records, 8–10 sample `EcoLocation` records, optional starter plant/task demo toggle. |

### Upgrade Path

- **Repository Interfaces:** Abstract classes (`PlantRepository`, `TaskRepository`, `ExploreRepository`, `EcoLocationRepository`, `PreferencesRepository`) decouple storage from Riverpod providers.
- **If dataset grows large:** Swap the JSON file adapter for **Drift (SQLite)** or **Isar** behind the same repository interfaces without touching feature screens.
- **Atomic Writes & Error Safety:** Write JSON to a temp file and rename to avoid partial corruption; validate `schemaVersion` on load with migration hooks; surface typed `StorageFailure` errors cleanly.
- **Reset & Export:** Profile screen supports JSON backup export (clipboard/share) and a confirmed "Reset Local Data" action that clears persisted records and media safely.

---

## 6. Images & Media Strategy

### Bundled Assets (`Source-code/Greenora/assets/`)

- `assets/images/` — curated WebP/JPEG photography for onboarding hero, plant guide cards, and eco location cards (compressed for mobile: ~800–1200 px wide, <150 KB each; optional `2.0x/` & `3.0x/` variants where appropriate).
- `assets/icons/` — minimal monochrome SVG icons rendered with `flutter_svg` (`^2.6.0`, already installed) inheriting theme color via `ColorFilter.mode`.
- `assets/illustrations/` — clean botanical vector illustrations for onboarding slides and empty states (`flutter_svg`).
- `assets/fonts/` — reserved for bundled fonts if offline font delivery is preferred over `google_fonts`.

### Dynamic & User-Picked Images

- **Planned packages (added in Milestone 5):** `image_picker` (camera/gallery selection) and optionally `cached_network_image` (if remote image URLs are introduced).
- **Storage Hygiene:** Copy picked photos into `greenora_media/<uuid>.jpg`, resize/compress (`maxWidth: 1280`, `imageQuality: 82`), and delete orphaned image files when a plant or log entry is removed.
- **Reusable `AppImage` Widget:** Single component handling:
  - Asset SVG vs. asset raster vs. local file vs. network URL
  - Consistent `BoxFit.cover`, rounded corners, and aspect ratio (`AspectRatio` / `cacheWidth` / `cacheHeight` to limit decoded memory)
  - Subtle branded placeholder shimmer/icon while loading
  - Clean fallback botanical icon card on missing file or decode failure
  - Accessibility `semanticLabel` support

---

## 7. Maps & Location Strategy

### Recommended Stack (Zero API-Key Default)

| Option | Pros | Cons | Recommendation |
|---|---|---|---|
| **`flutter_map` + `latlong2` + OpenStreetMap tiles** | No API key or billing required; works across Android, iOS, Web, and desktop; easy custom botanical markers. | Standard OSM tile servers have usage limits (use attribution + respectful caching; swap tile URL for production). | **Recommended default for MVP** |
| `google_maps_flutter` | Native vector maps, familiar UX, Street View/POI density. | Requires Google Cloud API keys, billing, and per-platform manifest/Info.plist setup; limited web/desktop parity. | Optional future swap behind `MapView` wrapper |

### Location Permissions & Offline/Error Handling (`geolocator`)

- **Planned packages (added in Milestone 6):** `flutter_map`, `latlong2`, `geolocator`, `url_launcher` (to open external turn-by-turn directions).
- **Platform Config:**
  - Android: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `INTERNET` in `AndroidManifest.xml`
  - iOS: `NSLocationWhenInUseUsageDescription` in `Info.plist`
- **Permission Flow:**
  1. Check location service enabled & permission status lazily when user opens `/map` (never block app launch).
  2. If granted: center on user position, show user-location indicator, sort nearby list by distance (Haversine via `geolocator`).
  3. If denied / permanently denied / unavailable (e.g., emulator or desktop): gracefully default to a seed city center, display a non-blocking banner with an "Enable Location" / "Open Settings" action, and keep the full map + list browsable.
- **Map Features:**
  - Category filter chips (`All`, `Nurseries`, `Community Gardens`, `Compost Hubs`, `Parks`, `Eco Stores`)
  - Custom themed SVG/widget markers with selected highlight state
  - Tap marker → animated bottom sheet (`LocationPreviewSheet`) with distance, hours, favorite button, and "View Details" / "Directions"
  - Toggle between **Map View** and **List View** (crucial for accessibility and offline/low-bandwidth resilience)
  - Tile error handling & OSM attribution widget (required by OSM tile usage policy)
  - Note: Map tile requests and external URL launching degrade gracefully offline with cached list data still fully usable.

---

## 8. Milestone-Based Implementation Roadmap

| Milestone | Scope | Key Deliverables | Exit Criteria |
|---|---|---|---|
| **M0 — Project Setup** *(Done)* | Scratch project, folder structure, base theme, router placeholder, lint rules. | `Source-code/Greenora/`, `pubspec.yaml`, `analysis_options.yaml`, `main.dart`, `app.dart`, `app_router.dart`, `app_theme.dart`. | `flutter analyze` clean; smoke test passes. |
| **M1 — Core Infrastructure & Design System** | Error types, extensions, asset constants, reusable UI primitives, Google Font hookup, persistent ThemeMode provider. | `lib/core/errors/`, `lib/core/extensions/`, `lib/core/utils/`, `lib/core/widgets/` (`AppCard`, `AppImage`, `SectionHeader`, `PrimaryButton`, `EmptyStateView`, `ErrorView`, `StatusChip`, `SearchField`, `AsyncValueView`). | Shared widgets covered by widget tests; `flutter analyze` clean. |
| **M2 — Models, Storage & Seed Data** | Immutable domain models, enums, repository interfaces, `LocalStorageService`, JSON file store, `SeedDataService`, Riverpod repository providers. | `lib/models/*.dart`, `lib/services/local/*.dart`, `lib/services/remote/api_client.dart`, `path_provider` & `uuid` added as direct deps. | Unit tests cover JSON round-trips, validation, derived due-date logic, persistence read/write, and schema migrations. |
| **M3 — Onboarding & Navigation Shell** | `AppRoutes`, onboarding redirect guard, `OnboardingScreen` (3 slides + starter prefs), `StatefulShellRoute` bottom navigation shell with 5 tabs. | `lib/app/router/`, `lib/features/onboarding/`, shell scaffold, SVG illustrations/icons added to `assets/`. | First launch routes to `/onboarding`; completing persists flag and lands on `/home`; tab state persists across switches. |
| **M4 — Explore Library & Home Dashboard** | Searchable/filterable `ExploreScreen`, `ExploreDetailScreen` (bookmarks & "Add to My Garden"), `HomeScreen` (greeting, today's tasks, quick stats, seasonal tip). | `lib/features/explore/`, `lib/features/home/`, seed plant images in `assets/images/`. | Search, category/difficulty filters, bookmarking, detail navigation, and Home task completion work end-to-end with persistence. |
| **M5 — Tracker, Care Logs & Local Photos** | `TrackerScreen` (My Plants & Care Tasks tabs), `AddEditPlantScreen`, `PlantDetailScreen` with care timeline, `ImagePickerField` + `ImageStorageService`, auto-rescheduling recurring tasks. | `lib/features/tracker/`, `image_picker` added, `greenora_media/` file cleanup logic. | Full CRUD for plants/tasks/logs; completing a recurring task schedules next due date & logs history; photo pick/delete works with fallback when cancelled. |
| **M6 — Interactive Maps & Eco Locations** | `LocationService`, `EcoMapScreen` (`flutter_map` + OSM + custom markers + filter bar + list toggle + preview sheet), `EcoLocationDetailScreen`, directions launcher, platform permissions. | `lib/features/maps/`, `lib/services/location/`, `flutter_map`, `latlong2`, `geolocator`, `url_launcher` added; Android/iOS permission entries configured. | Map renders with markers & attribution; filtering, list toggle, favorites, detail view, and denied-permission fallback all verified. |
| **M7 — Profile, Settings & Visual Polish** | `ProfileScreen` (display name, stats, theme toggle, metric/imperial units, JSON export, reset data), responsive layout checks, dark-mode contrast audit, micro-animations. | `lib/features/profile/`, refined spacing/typography, accessibility semantics pass. | Theme switch persists across restart; reset clears storage + media safely; light & dark modes visually verified. |
| **M8 — Testing, QA & Release Readiness** | Full test suite run, integration/navigation flow tests, edge-case hardening, README run guide, platform build check (Android APK / Web / Windows*). | Expanded `test/unit/`, `test/widget/`, `integration_test/` (optional), `Source-code/Greenora/README.md`. | `flutter analyze` zero warnings; all unit/widget tests pass; target platform build succeeds. |

> *Windows desktop builds with plugins require Windows Developer Mode enabled for symlink support.

---

## 9. Testing Strategy

### 1. Unit Tests (`test/unit/`)
- **Models & Serialization:** `fromJson`/`toJson` round-trips, `copyWith`, equality, invalid/missing field defaults for every model.
- **Domain Logic:** `GardenPlant.nextWateringDue`, `isOverdue`, recurring `CareTask` rescheduling, distance calculation & sorting, search/filter matching.
- **Services & Repositories:** In-memory / temp-dir tests for `LocalStorageService`, JSON atomic write/corrupt-file recovery, `ImageStorageService` orphan cleanup, `LocationService` permission state mapping (mocked).
- **Providers:** Riverpod `ProviderContainer` tests with overridden repositories verifying state transitions, bookmarks, filters, and theme persistence.

### 2. Widget Tests (`test/widget/`)
- **Core Widgets:** `AppImage` (asset/missing/error fallback), `EmptyStateView`, `ErrorView`, `TaskTile` toggle callback, `SearchField` clear behavior, `FilterChipBar` selection.
- **Screen Tests:**
  - Onboarding flow advances slides and completes.
  - Explore filters & search narrow results and open detail route.
  - Add/Edit Plant form validates required fields and submits.
  - Tracker completes a task and updates the list.
  - Eco Map renders filter chips, switches to List View, shows denied-permission fallback banner (map tiles mocked/stubbed in widget tests).
  - Profile switches theme mode and confirms reset dialog.

### 3. Navigation & Smoke Tests (`test/`)
- Redirect guard: un-onboarded → `/onboarding`; onboarded → `/home`.
- Bottom navigation preserves state across all 5 tabs.
- Invalid detail ID renders `NotFoundView` cleanly.

### 4. Manual & Quality Checks (Per Milestone)
- `flutter analyze` — must report **0 issues**
- `flutter test` — all unit and widget tests passing
- Responsive check on narrow phone (360×640), standard phone (390×844), and tablet/wide width
- Light & Dark theme contrast and overflow checks (`RenderFlex` free)
- Accessibility check: semantic labels on icon buttons/images, minimum 48×48 touch targets, readable text scaling

---

## 10. Open Decisions for Approval

Before starting **Milestone 1**, please confirm:

1. **Product Domain:** Is the **plant-care, garden tracker & eco-location map** scope right for Greenora, or would you like to adjust any screens/models/features?
2. **Map Provider:** Confirm **`flutter_map` + OpenStreetMap** (zero API key, cross-platform) vs. **`google_maps_flutter`** (requires API key & billing).
3. **Photo Scope:** Confirm whether user-captured photos (**camera/gallery via `image_picker`**) should be included in M5, or keep M5 bundled-images-only first.
4. **Backend Scope:** Confirm **offline-first local storage** for v1 (with remote abstraction ready), or specify a backend (Firebase / Supabase / REST API).
5. **Target Platforms:** Confirm priority targets (e.g., Android, iOS, Web, Windows).
