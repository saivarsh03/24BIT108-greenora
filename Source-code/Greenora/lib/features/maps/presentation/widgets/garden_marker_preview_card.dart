import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/models/garden.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Preview card displayed at the bottom of the map when a marker is selected.
class GardenMarkerPreviewCard extends StatelessWidget {
  const GardenMarkerPreviewCard({
    required this.garden,
    required this.memberCount,
    required this.onViewDetails,
    required this.onClose,
    super.key,
  });

  final Garden garden;
  final int memberCount;
  final VoidCallback onViewDetails;
  final VoidCallback onClose;

  Future<void> _openDirections(BuildContext context) async {
    final uri = Uri.https(
      'www.google.com',
      '/maps/dir/',
      {
        'api': '1',
        'destination': '${garden.latitude},${garden.longitude}',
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
          SnackBar(content: Text('Could not open directions for ${garden.name}.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Card(
      elevation: AppElevation.floating,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.xlAll,
        side: BorderSide(color: semantic.cardBorder),
      ),
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage(
                  assetPath: garden.imageAsset,
                  width: 80,
                  height: 80,
                  cacheWidth: 260,
                  borderRadius: AppRadius.mdAll,
                  semanticLabel: garden.semanticLabel,
                  fallbackIcon: garden.fallbackIcon,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: AppRadius.pillAll,
                            ),
                            child: Text(
                              garden.category.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.star_rounded,
                            size: AppIconSize.xs,
                            color: semantic.warning,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            garden.rating.toStringAsFixed(1),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        garden.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${garden.latitude.toStringAsFixed(4)}, ${garden.longitude.toStringAsFixed(4)} • Sample',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.plumAccent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '$memberCount members • ${garden.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  tooltip: 'Close preview',
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.close_rounded,
                    size: AppIconSize.sm,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onViewDetails,
                    icon: const Icon(
                      Icons.info_outline_rounded,
                      size: AppIconSize.xs,
                    ),
                    label: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => _openDirections(context),
                  icon: const Icon(
                    Icons.directions_rounded,
                    size: AppIconSize.xs,
                  ),
                  label: const Text('Directions'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
