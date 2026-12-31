import 'package:flutter_map/flutter_map.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Interactive OpenStreetMap preview card with marker pin and directions CTA.
///
/// Uses `flutter_map` (zero API key required) with graceful offline tile
/// fallback background and safe `url_launcher` error handling.
class GardenMapPreview extends StatelessWidget {
  const GardenMapPreview({
    required this.gardenName,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.onCopyAddress,
    super.key,
  });

  final String gardenName;
  final String address;
  final double latitude;
  final double longitude;
  final VoidCallback? onCopyAddress;

  Future<void> _openDirections(BuildContext context) async {
    final uri = Uri.https(
      'www.google.com',
      '/maps/dir/',
      {
        'api': '1',
        'destination': '$latitude,$longitude',
      },
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Could not open maps app for $gardenName.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final point = LatLng(latitude, longitude);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            child: SizedBox(
              height: 196,
              width: double.infinity,
              child: Stack(
                children: [
                  ColoredBox(
                    color: semantic.peachTint,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: point,
                        initialZoom: 14.5,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.pinchZoom |
                              InteractiveFlag.drag |
                              InteractiveFlag.doubleTapZoom,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.greenora.greenora',
                          errorTileCallback: (tile, error, stackTrace) {
                            // Tiles degrade gracefully to warm backdrop offline.
                          },
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: point,
                              width: 48,
                              height: 48,
                              alignment: Alignment.topCenter,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.terracotta,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.white,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: semantic.subtleShadow,
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.eco_rounded,
                                  color: AppColors.white,
                                  size: AppIconSize.sm,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.xs,
                    left: AppSpacing.xs,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLowest
                            .withValues(alpha: 0.9),
                        borderRadius: AppRadius.smAll,
                      ),
                      child: Text(
                        '© OpenStreetMap',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLowest
                            .withValues(alpha: 0.92),
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: AppIconSize.sm,
                      color: semantic.terracottaAccent,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        address,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openDirections(context),
                      icon: const Icon(
                        Icons.directions_rounded,
                        size: AppIconSize.sm,
                      ),
                      label: const Text('Get Directions'),
                    ),
                    if (onCopyAddress != null)
                      OutlinedButton.icon(
                        onPressed: onCopyAddress,
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: AppIconSize.xs,
                        ),
                        label: const Text('Copy Address'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
