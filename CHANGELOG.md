# Changelog

All notable changes to **Greenora** (`1.0.0+1`) are documented in this file.

## [1.0.0] - 2026-12-31

### Added
- **Project Foundation & Architecture**: Brand-new Flutter project in `Source-code/Greenora/` with feature-first folder structure, `IMPLEMENTATION_PLAN.md`, `flutter_riverpod`, `go_router`, and strict lint rules.
- **Material 3 Theme (Light & Dark)**: Custom palette using Terracotta (`#C8795B`), Dusty Peach (`#E8C9B5`), Warm Cream (`#F7F0E6`), Muted Plum (`#766477`), Dark Cocoa (`#493B36`), and White (`#FFFFFF`), with semantic `ThemeExtension` and persistent `ThemeMode`.
- **5-Tab Persistent Navigation**: `StatefulShellRoute.indexedStack` shell across **Home**, **Explore**, **Community**, **Learn**, and **Profile** with selected/unselected icon states and preserved stacks.
- **Home Dashboard**: Welcome header, live search, swipeable gardening hero carousel, quick actions, responsive KPI statistics, featured gardens, upcoming events, and dismissible announcements.
- **Curated Gardening Photography**: 9 offline-bundled royalty-free photographs spanning vegetables, flowers, organic gardens, composting, planting, watering, and community activities, plus `AppImage` with `CachedNetworkImage` caching, loading indicators, and branded fallbacks.
- **Explore Gardens & Details**: Searchable/filterable/sortable garden cards with favorites, live member counts, nested Garden Details with gallery fullscreen viewer, facilities, activities, members stack, Join/Leave sync, OpenStreetMap preview, copy address, and external directions.
- **Interactive OpenStreetMap (`flutter_map`)**: Full-screen Gardens Map at `/explore/map` with labelled sample coordinates, category filters, zoom controls, marker preview cards, and `geolocator` current-location support with Android/iOS permissions.
- **Community Feed & Create Posts**: Social feed with pinned announcements, avatars, dates, photos, topic filters, likes, comments bottom sheet with deletion, and dedicated Create Post screen (`/community/new`) with validation, gallery/camera photo picker, preview, publish, and discard confirmation.
- **Learning Hub & Progress**: 6 requested categories (Beginner, Organic, Composting, Plant Care, Water Management, Sustainable), interactive step-by-step lessons, completion percentages, bookmarks, and auto-completion.
- **Activities, Events & Registration**: Separate Upcoming, Registered, and Completed tabs with category filters, confirmation dialogs for registration/cancellation, and local persistence.
- **My Progress & Gardening Tasks**: Live progress dashboard with radial ring painter, weekly activity bar chart, pillar breakdown bars, dynamic achievement badges, and full Gardening Tasks CRUD manager (Pending/Completed tabs, descriptions, due dates, overdue highlights).
- **User Profile**: Editable profile details (name, bio, location, garden style) with gallery/camera avatar photo picker, Joined & Saved Gardens, Learning History, Activity History, and preferences.
- **Offline-First Database (`hive_ce`)**: 7 named Hive boxes persisting profile + avatar, joined/saved gardens, user-created posts + photos, likes, comments, learning steps/completions/bookmarks, tasks, event registrations, read/unread notifications, and theme mode across restarts.
- **Unified Search & Notification Center**: Cross-domain search (`/home/search`) and persistent unread-badged Notification Center (`/home/notifications`).
- **Release Polish & Verification**: Shared `EmptyStateView`, `showAppSnackBar`, smooth fade-slide route transitions, branded Android launcher icon & splash screen, updated app label (`Greenora`), `.gitignore` protecting `apk/` binaries, and responsive overflow fixes verified at `360×640`, `390×844`, and `1024×900`.

### Verified
- `flutter pub get` — passed
- `flutter analyze` — 0 issues
- `flutter test` — 50/50 passed
