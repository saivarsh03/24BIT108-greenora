import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/features/maps/presentation/widgets/garden_marker_preview_card.dart';
import 'package:greenora/features/maps/providers/gardens_map_provider.dart';
import 'package:greenora/models/garden.dart';
import 'package:greenora/services/location/location_service.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive OpenStreetMap screen showing all Greenora gardens with
/// labelled sample coordinates, category filters, zoom controls, marker
/// selection, current-location support, and navigation to Garden Details.
class GardensMapScreen extends ConsumerStatefulWidget {
  const GardensMapScreen({super.key});

  /// Default sample center (Portland, OR).
  static const LatLng defaultSampleCenter = LatLng(45.5120, -122.6580);
  static const double defaultZoom = 12.6;

  @override
  ConsumerState<GardensMapScreen> createState() => _GardensMapScreenState();
}

class _GardensMapScreenState extends ConsumerState<GardensMapScreen> {
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final nextZoom = (_mapController.camera.zoom + delta).clamp(3.0, 18.0);
    _mapController.move(_mapController.camera.center, nextZoom);
    ref.read(gardensMapProvider.notifier).setZoom(nextZoom);
  }

  void _resetView() {
    _mapController.move(
      GardensMapScreen.defaultSampleCenter,
      GardensMapScreen.defaultZoom,
    );
    ref.read(gardensMapProvider.notifier).setZoom(GardensMapScreen.defaultZoom);
  }

  void _onSelectGarden(Garden garden) {
    ref.read(gardensMapProvider.notifier).selectGarden(garden.id);
    _mapController.move(
      LatLng(garden.latitude, garden.longitude),
      (_mapController.camera.zoom < 13.8) ? 13.8 : _mapController.camera.zoom,
    );
  }

  Future<void> _locateUser() async {
    final notifier = ref.read(gardensMapProvider.notifier);
    final locationService = ref.read(locationServiceProvider);
    notifier.setLocating(true);

    final result = await locationService.getCurrentLocation();
    if (!mounted) return;

    if (result.isSuccess) {
      notifier.setUserLocation(result.position!);
      _mapController.move(result.position!, 14.0);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Centered on your current location.')),
        );
      return;
    }

    notifier.setLocating(false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.message ??
                'Could not access location. Showing sample coordinates.',
          ),
          action: result.status == LocationStatus.deniedForever
              ? SnackBarAction(
                  label: 'Settings',
                  onPressed: locationService.openAppSettings,
                )
              : (result.status == LocationStatus.serviceDisabled
                  ? SnackBarAction(
                      label: 'Enable',
                      onPressed: locationService.openLocationSettings,
                    )
                  : null),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final mapState = ref.watch(gardensMapProvider);
    final mapNotifier = ref.read(gardensMapProvider.notifier);
    final gardens = ref.watch(mapFilteredGardensProvider);
    final joinedIds = ref.watch(exploreProvider).joinedGardenIds;

    Garden? selectedGarden;
    if (mapState.selectedGardenId != null) {
      for (final g in gardens) {
        if (g.id == mapState.selectedGardenId) {
          selectedGarden = g;
          break;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gardens Map'),
        actions: [
          IconButton(
            onPressed: _resetView,
            tooltip: 'Reset map view',
            icon: const Icon(Icons.center_focus_strong_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Stack(
        children: [
          // Interactive OpenStreetMap layer
          ColoredBox(
            color: semantic.peachTint,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: GardensMapScreen.defaultSampleCenter,
                initialZoom: GardensMapScreen.defaultZoom,
                minZoom: 3,
                maxZoom: 18,
                onTap: (tapPosition, point) => mapNotifier.selectGarden(null),
                onPositionChanged: (camera, hasGesture) {
                  if (hasGesture) {
                    mapNotifier.setZoom(camera.zoom);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.greenora.greenora',
                  errorTileCallback: (tile, error, stackTrace) {
                    // Graceful warm backdrop when offline or tile blocked.
                  },
                ),
                MarkerLayer(
                  markers: [
                    for (final garden in gardens)
                      Marker(
                        point: LatLng(garden.latitude, garden.longitude),
                        width: mapState.selectedGardenId == garden.id
                            ? 160
                            : 52,
                        height: mapState.selectedGardenId == garden.id
                            ? 76
                            : 52,
                        alignment: Alignment.topCenter,
                        child: _GardenMapPin(
                          garden: garden,
                          isSelected: mapState.selectedGardenId == garden.id,
                          onTap: () => _onSelectGarden(garden),
                        ),
                      ),
                    if (mapState.userLocation != null)
                      Marker(
                        point: mapState.userLocation!,
                        width: 44,
                        height: 44,
                        child: Semantics(
                          label: 'Your current location',
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  semantic.plumAccent.withValues(alpha: 0.24),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: semantic.plumAccent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.white,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Top overlay: Sample coordinates pill + category filters
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest.withValues(alpha: 0.94),
                    borderRadius: AppRadius.pillAll,
                    border: Border.all(color: semantic.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: AppIconSize.xs,
                        color: semantic.plumAccent,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          'Sample coordinates • ${gardens.length} gardens',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  key: const PageStorageKey<String>('map_category_chips'),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: mapState.selectedCategory == null,
                        onSelected: (_) => mapNotifier.selectCategory(null),
                      ),
                      for (final category in GardenCategory.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(category.label),
                          selected: mapState.selectedCategory == category,
                          onSelected: (_) =>
                              mapNotifier.selectCategory(category),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Right overlay: Zoom controls + My Location button
          Positioned(
            right: AppSpacing.md,
            bottom: selectedGarden != null ? 212 : AppSpacing.xxl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  elevation: AppElevation.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.lgAll,
                    side: BorderSide(color: semantic.cardBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _zoomBy(1),
                        tooltip: 'Zoom in',
                        icon: const Icon(Icons.add_rounded),
                      ),
                      Divider(
                        height: 1,
                        indent: 8,
                        endIndent: 8,
                        color: semantic.cardBorder,
                      ),
                      IconButton(
                        onPressed: () => _zoomBy(-1),
                        tooltip: 'Zoom out',
                        icon: const Icon(Icons.remove_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FloatingActionButton.small(
                  heroTag: 'gardens_map_locate_fab',
                  onPressed: mapState.isLocating ? null : _locateUser,
                  tooltip: 'My location',
                  backgroundColor: colors.surfaceContainerLowest,
                  foregroundColor: semantic.terracottaAccent,
                  child: mapState.isLocating
                      ? Icon(
                          Icons.gps_not_fixed_rounded,
                          size: AppIconSize.sm,
                          color: semantic.plumAccent,
                        )
                      : const Icon(Icons.my_location_rounded),
                ),
              ],
            ),
          ),

          // OpenStreetMap attribution
          Positioned(
            left: AppSpacing.sm,
            bottom: selectedGarden != null ? 202 : AppSpacing.sm,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest.withValues(alpha: 0.9),
                borderRadius: AppRadius.smAll,
              ),
              child: Text(
                '© OpenStreetMap contributors',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),

          // Selected marker preview card
          if (selectedGarden != null)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: GardenMarkerPreviewCard(
                    garden: selectedGarden,
                    memberCount: selectedGarden.memberCount +
                        (joinedIds.contains(selectedGarden.id) ? 1 : 0),
                    onClose: () => mapNotifier.selectGarden(null),
                    onViewDetails: () => context.push(
                      AppRoutes.gardenDetailPath(selectedGarden!.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GardenMapPin extends StatelessWidget {
  const _GardenMapPin({
    required this.garden,
    required this.isSelected,
    required this.onTap,
  });

  final Garden garden;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.appColors;

    return Semantics(
      button: true,
      label: 'Select garden marker ${garden.name}',
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.xxs),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkCocoa,
                  borderRadius: AppRadius.pillAll,
                  boxShadow: [
                    BoxShadow(
                      color: semantic.subtleShadow,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  garden.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.warmCream,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isSelected ? 44 : 38,
              height: isSelected ? 44 : 38,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.terracotta
                    : AppColors.mutedPlum,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white,
                  width: isSelected ? 3 : 2.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: semantic.subtleShadow,
                    blurRadius: isSelected ? 10 : 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                garden.fallbackIcon,
                size: isSelected ? AppIconSize.sm : AppIconSize.xs,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
