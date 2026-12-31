# Contributing to GREENORA

Thank you for helping improve **GREENORA** (APP ID: `269`).

## Development Workflow

1. Create a focused feature or fix branch from `main` (for example, `feat/reminder-notifications` or `fix/map-zoom-label`).
2. Keep changes small, cohesive, and aligned with the feature-first layout under `Source-code/Greenora/lib/`.
3. Follow all lint rules configured in `Source-code/Greenora/analysis_options.yaml`:
   - `prefer_single_quotes`
   - `prefer_const_constructors`
   - `prefer_const_declarations`
   - `prefer_final_locals`
   - `avoid_print`
   - `always_use_package_imports`

## Verification Before Opening a PR

Run from `Source-code/Greenora/`:

```bash
flutter pub get
flutter analyze
flutter test
```

Ensure static analysis reports **0 issues** and all tests pass.

## Commit Guidelines

- Write clear, imperative commit messages summarizing real changes (for example, `test: add unit tests for UserProfile initials`).
- Never commit secrets, keystores (`*.jks`, `*.keystore`), `key.properties`, or sensitive log files.
- Prefer uploading release binaries as GitHub Release assets rather than committing large APKs/AABs.
