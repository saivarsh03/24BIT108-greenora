# Greenora `lib/` Structure

- `main.dart` — App bootstrap and Riverpod `ProviderScope`.
- `app/` — Root app widget (`app.dart`), routing (`router/`), and Material 3 themes (`theme/`).
- `core/` — Cross-feature building blocks:
  - `constants/` — App metadata, spacing/radius tokens, storage keys, asset paths.
  - `errors/` — Typed exceptions and failure models.
  - `extensions/` — `BuildContext`, `DateTime`, and `String` helpers.
  - `utils/` — Formatters, validators, and pure helper functions.
  - `widgets/` — Reusable UI primitives grouped by role (`buttons/`, `cards/`, `inputs/`, `feedback/`, `layout/`, `media/`).
- `models/` — Immutable domain models and shared `enums/`.
- `services/` — Side-effecting infrastructure (`local/`, `location/`, `remote/`, `repositories/`).
- `features/` — Feature-first modules (`onboarding/`, `home/`, `explore/`, `tracker/`, `maps/`, `profile/`), each containing:
  - `presentation/screens/` — Route-level screens.
  - `presentation/widgets/` — Feature-specific reusable widgets.
  - `providers/` — Riverpod state notifiers and providers.
