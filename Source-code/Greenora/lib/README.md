# Greenora `lib/` Structure

- **APP ID:** 269
- **APP NAME:** GREENORA

- `main.dart` — App bootstrap, Hive CE initialization (`GreenoraLocalDb.instance.init()`), and Riverpod `ProviderScope`.
- `app/` — Root app widget (`app.dart`), routing & transitions (`router/`), and Material 3 light/dark themes (`theme/`).
- `core/` — Cross-feature building blocks:
  - `constants/` — App metadata, spacing/radius tokens, storage keys, asset paths, and curated `GardenImages` catalog.
  - `errors/` — Typed exceptions and failure models.
  - `extensions/` — `BuildContext`, `DateTime`, and `String` helpers.
  - `utils/` — Formatters, validators, and pure helper functions.
  - `widgets/` — Reusable UI primitives grouped by role (`buttons/`, `cards/`, `inputs/`, `feedback/`, `layout/`, `media/`).
- `models/` — Immutable domain models with JSON serialization and shared `enums/`.
- `services/` — Infrastructure layer:
  - `local/` — `GreenoraLocalDb` (Hive CE 7-box store), feature storage adapters, and `PhotoPickerService`.
  - `location/` — `LocationService` (`geolocator` abstraction).
  - `remote/` & `repositories/` — Reserved abstractions for future backend sync.
- `features/` — Feature-first modules (`community/`, `events/`, `explore/`, `home/`, `learn/`, `maps/`, `notifications/`, `onboarding/`, `profile/`, `progress/`, `search/`, `tracker/`), each organized into `presentation/{screens,widgets}/` and `providers/`.
