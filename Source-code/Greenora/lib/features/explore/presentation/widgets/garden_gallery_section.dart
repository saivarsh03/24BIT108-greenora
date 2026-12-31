import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal photo gallery with an interactive fullscreen swipe viewer.
class GardenGallerySection extends StatelessWidget {
  const GardenGallerySection({
    required this.images,
    required this.gardenName,
    required this.fallbackIcon,
    super.key,
  });

  final List<String> images;
  final String gardenName;
  final IconData fallbackIcon;

  void _openViewer(BuildContext context, int initialIndex) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _FullscreenGalleryDialog(
        images: images,
        initialIndex: initialIndex,
        gardenName: gardenName,
        fallbackIcon: fallbackIcon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 96,
      child: ListView.separated(
        key: PageStorageKey<String>('gallery_$gardenName'),
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final path = images[index];
          return Semantics(
            button: true,
            label: 'Open gallery photo ${index + 1} of $gardenName',
            child: InkWell(
              onTap: () => _openViewer(context, index),
              borderRadius: AppRadius.mdAll,
              child: Container(
                width: 132,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(
                    color: context.appColors.cardBorder,
                    width: AppElevation.borderWidth,
                  ),
                ),
                child: AppImage(
                  assetPath: path,
                  cacheWidth: 360,
                  borderRadius: AppRadius.mdAll,
                  semanticLabel: '$gardenName gallery photo ${index + 1}',
                  fallbackIcon: fallbackIcon,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FullscreenGalleryDialog extends StatefulWidget {
  const _FullscreenGalleryDialog({
    required this.images,
    required this.initialIndex,
    required this.gardenName,
    required this.fallbackIcon,
  });

  final List<String> images;
  final int initialIndex;
  final String gardenName;
  final IconData fallbackIcon;

  @override
  State<_FullscreenGalleryDialog> createState() =>
      _FullscreenGalleryDialogState();
}

class _FullscreenGalleryDialogState extends State<_FullscreenGalleryDialog> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog.fullscreen(
      backgroundColor: AppColors.darkBackground,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.gardenName} (${_currentIndex + 1}/${widget.images.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.warmCream,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close gallery',
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.warmCream,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.images.length,
                onPageChanged: (index) =>
                    setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  return Center(
                    child: Padding(
                      padding: AppSpacing.screenPadding,
                      child: AppImage(
                        assetPath: widget.images[index],
                        fit: BoxFit.contain,
                        borderRadius: AppRadius.lgAll,
                        semanticLabel:
                            '${widget.gardenName} photo ${index + 1}',
                        fallbackIcon: widget.fallbackIcon,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
