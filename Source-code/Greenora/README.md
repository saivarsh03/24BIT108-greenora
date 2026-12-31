# GREENORA

- **APP ID:** 269
- **APP NAME:** GREENORA
- **Package ID:** `com.greenora.greenora`
- **Version:** `1.0.0+1`
- **Framework:** Flutter `3.50.3` / Dart `3.14.3` (Material 3)

Clean, modular, offline-first Flutter application for urban gardening, community sharing, plant care learning, events, and personal progress tracking.

---

## Features

- **Home Dashboard:** Welcome banner, live inline search, swipeable hero carousel, quick actions, responsive KPI stats, featured gardens, upcoming events, and dismissible announcements.
- **Explore Gardens & Details:** Searchable, filterable, and sortable garden cards with favorites, live member counts, nested detail screens with fullscreen photo gallery, facilities, activities, member stack, Join/Leave sync, OpenStreetMap preview, copy address, and external directions.
- **Interactive Map (`flutter_map`):** OpenStreetMap integration with labelled sample garden coordinates, category filters, zoom controls, marker preview cards, and `geolocator` current-location support with runtime permissions.
- **Community Feed & Create Posts:** Official announcements and member posts with avatars, dates, photos, category filters, optimistic likes, comment bottom sheets with local deletion, and a validated Create Post screen with gallery/camera photo preview.
- **Learning Hub & Progress:** Six categories (*Beginner Gardening*, *Organic Gardening*, *Composting*, *Plant Care*, *Water Management*, *Sustainable Gardening*), search, bookmarks, interactive step-by-step lessons, completion percentages, and auto-completion.
- **Activities & Events:** *Upcoming*, *Registered*, and *Completed* tabs, category filters, confirmation dialogs for registration/cancellation, live spot tracking, and local persistence.
- **My Progress & Gardening Tasks:** Radial progress ring, KPI grid, 7-day weekly activity chart, breakdown bars, dynamic achievement badges, and a full CRUD Gardening Tasks manager with *Pending* and *Completed* tabs, due dates, and overdue indicators.
- **User Profile:** Editable display name, bio, location, garden style, gallery/camera avatar selection, joined & saved gardens, learning history, activity history, and dark/light theme toggle.
- **Unified Search & Notifications:** Global search across gardens, learning topics, and community posts, plus an in-app notification center with unread badge, filters, and persistent read/unread status.
- **Offline-First Persistence (`hive_ce`):** Seven named Hive boxes persisting profile, gardens, favorites, user posts, likes, comments, learning progress, tasks, event registrations, notification read status, and theme preferences.

---

## End Users

- **Beginner & Urban Gardeners:** Learn foundational plant care and manage small balcony or indoor collections easily.
- **Community Garden Members:** Discover local plots, join groups, swap seedlings, and RSVP to neighborhood events.
- **Organic & Sustainable Growers:** Follow composting, water conservation, and chemical-free growing guides.
- **Garden Organizers / Hosts:** Publish announcements, showcase garden amenities, and track member participation.
- **Everyday Plant Owners:** Keep up with daily watering, pruning, and repotting tasks with clear progress feedback.

---

## Workflow (Technical)

### Architecture & State Flow

1. **Bootstrap (`lib/main.dart`):** Initializes Flutter bindings and opens all Hive CE boxes via `GreenoraLocalDb.instance.init()` before mounting `ProviderScope` → `GreenoraApp`.
2. **Routing (`lib/app/router/`):** `go_router` uses `StatefulShellRoute.indexedStack` with 5 persistent tab branches (*Home*, *Explore*, *Community*, *Learn*, *Profile*), dedicated navigator keys per branch, and shared fade-slide transitions (`buildGreenoraTransitionPage`).
3. **Theming (`lib/app/theme/`):** Material 3 light & dark themes built with Terracotta (`#C8795B`), Dusty Peach (`#E8C9B5`), Warm Cream (`#F7F0E6`), Muted Plum (`#766477`), Dark Cocoa (`#493B36`), and White (`#FFFFFF`), exposed through `AppTheme`, `AppSemanticColors` (`ThemeExtension`), `AppSpacing`, `AppRadius`, and `AppIconSize`.
4. **State & Persistence (`lib/features/*/providers/`, `lib/services/local/`):** Riverpod `Notifier` classes apply immediate optimistic updates for smooth UX and asynchronously persist state into 7 Hive CE boxes (with automatic `shared_preferences` fallback when Hive is unavailable in isolated tests).
5. **Derived Analytics:** `progressSummaryProvider` aggregates live state across Explore, Learn, Events, and Tasks to drive `MyProgressScreen` charts and badges automatically.
6. **Device Integrations:**
   - `flutter_map` + `latlong2` for interactive OpenStreetMap rendering.
   - `geolocator` (behind `LocationService`) for current location with graceful permission fallbacks.
   - `image_picker` (behind `PhotoPickerService`) for cross-platform `Uint8List` gallery/camera selection.
   - `cached_network_image` inside `AppImage` for cached remote images, loading indicators, and branded local fallbacks.
   - `url_launcher` for external turn-by-turn map directions.

### Key Directories

- `lib/app/` — Root app widget, `go_router` config, transitions, Material 3 themes.
- `lib/core/` — App constants, asset paths, photo catalog, reusable widgets (`AppImage`, `EmptyStateView`, `SectionHeader`, `showAppSnackBar`).
- `lib/models/` — Immutable domain models with `copyWith` and JSON serialization.
- `lib/services/` — `GreenoraLocalDb` (Hive CE), domain storage adapters, `LocationService`, `PhotoPickerService`.
- `lib/features/` — Feature-first modules: `home`, `explore`, `maps`, `community`, `learn`, `events`, `tracker`, `progress`, `profile`, `search`, `notifications`, `onboarding`.
- `test/` — Unit, persistence restart, widget, and multi-viewport responsive overflow tests (`360×640`, `390×844`, `1024×900`).

### Development & Verification

```bash
# Install packages
flutter pub get

# Static analysis (must report 0 issues)
flutter analyze

# Full unit, widget, persistence & responsive test suite (50/50)
flutter test

# Run locally
flutter run -d chrome

# Build Android release artifacts (JDK 17+/21 & Android SDK)
flutter build apk --release
flutter build appbundle --release
```

### Dependencies Summary

`flutter_riverpod`, `go_router`, `hive_ce`, `hive_ce_flutter`, `shared_preferences`, `flutter_map`, `latlong2`, `geolocator`, `url_launcher`, `image_picker`, `cached_network_image`, `flutter_svg`, `google_fonts`, `intl`.
