import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Swipeable gardening hero image carousel with warm editorial scrim & CTAs.
class HomeHeroCarousel extends StatefulWidget {
  const HomeHeroCarousel({
    required this.banners,
    required this.activeIndex,
    required this.onPageChanged,
    required this.onCtaTap,
    super.key,
  });

  final List<HeroBannerItem> banners;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<HeroBannerItem> onCtaTap;

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.activeIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final bannerHeight = screenWidth >= 700 ? 280.0 : 230.0;

    return Column(
      children: [
        SizedBox(
          height: bannerHeight,
          child: PageView.builder(
            key: const PageStorageKey<String>('home_hero_carousel'),
            controller: _pageController,
            itemCount: widget.banners.length,
            onPageChanged: widget.onPageChanged,
            itemBuilder: (context, index) {
              final banner = widget.banners[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: _HeroBannerCard(
                  banner: banner,
                  onTap: () => widget.onCtaTap(banner),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                width: widget.activeIndex == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.activeIndex == i
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({
    required this.banner,
    required this.onTap,
  });

  final HeroBannerItem banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: AppRadius.xlAll,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(
            assetPath: banner.imageAsset,
            semanticLabel: banner.title.replaceAll('\n', ' '),
          ),
          // Warm cocoa scrim ensuring crisp readable text on any photo.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.darkCocoa.withValues(alpha: 0.88),
                  AppColors.darkCocoa.withValues(alpha: 0.52),
                  AppColors.darkCocoa.withValues(alpha: 0.14),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dustyPeach.withValues(alpha: 0.92),
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    banner.eyebrow,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.darkCocoa,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      banner.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.warmCream,
                        height: 1.18,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        banner.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.dustyPeach,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.pillAll,
                        ),
                      ),
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        size: AppIconSize.xs,
                      ),
                      label: Text(banner.ctaLabel),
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
