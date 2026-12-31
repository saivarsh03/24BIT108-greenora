import 'package:cached_network_image/cached_network_image.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable image widget supporting bundled assets and cached network URLs
/// with warm loading indicators and graceful fallback imagery.
///
/// Priority:
/// 1. If [networkUrl] is provided and non-empty, loads via [CachedNetworkImage]
///    (memory + disk cached). On error, falls back to [fallbackAssetPath] or
///    [assetPath], and finally to the branded botanical fallback widget.
/// 2. Otherwise loads bundled [assetPath] via [Image.asset] with smooth fade-in
///    and a branded fallback on error.
class AppImage extends StatelessWidget {
  const AppImage({
    this.assetPath,
    this.networkUrl,
    this.fallbackAssetPath,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.width,
    this.height,
    this.cacheWidth,
    this.cacheHeight,
    this.semanticLabel,
    this.fallbackIcon = Icons.local_florist_rounded,
    this.showLoadingIndicator = true,
    super.key,
  });

  final String? assetPath;
  final String? networkUrl;
  final String? fallbackAssetPath;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final int? cacheHeight;
  final String? semanticLabel;
  final IconData fallbackIcon;
  final bool showLoadingIndicator;

  bool get _hasNetworkUrl =>
      networkUrl != null && networkUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_hasNetworkUrl) {
      content = CachedNetworkImage(
        imageUrl: networkUrl!.trim(),
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: cacheWidth,
        memCacheHeight: cacheHeight,
        fadeInDuration: const Duration(milliseconds: 220),
        fadeOutDuration: const Duration(milliseconds: 140),
        progressIndicatorBuilder: showLoadingIndicator
            ? (context, url, progress) => _LoadingPlaceholder(
                  width: width,
                  height: height,
                  progress: progress.progress,
                )
            : null,
        placeholder: showLoadingIndicator
            ? null
            : (context, url) => _LoadingPlaceholder(
                  width: width,
                  height: height,
                  showSpinner: false,
                ),
        errorWidget: (context, url, error) => _buildAssetOrBrandedFallback(
          fallbackAssetPath ?? assetPath,
        ),
      );
    } else if (assetPath != null && assetPath!.isNotEmpty) {
      content = _buildAssetImage(assetPath!);
    } else {
      content = _BrandedFallback(
        width: width,
        height: height,
        icon: fallbackIcon,
        semanticLabel: semanticLabel,
      );
    }

    if (borderRadius == null) {
      return content;
    }

    return ClipRRect(
      borderRadius: borderRadius!,
      child: content,
    );
  }

  Widget _buildAssetOrBrandedFallback(String? path) {
    if (path != null && path.isNotEmpty) {
      return _buildAssetImage(path);
    }
    return _BrandedFallback(
      width: width,
      height: height,
      icon: fallbackIcon,
      semanticLabel: semanticLabel,
    );
  }

  Widget _buildAssetImage(String path) {
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      semanticLabel: semanticLabel,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) {
          return child;
        }
        return Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.center,
          children: [
            if (frame == null)
              _LoadingPlaceholder(
                width: width,
                height: height,
                showSpinner: false,
              ),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _BrandedFallback(
          width: width,
          height: height,
          icon: fallbackIcon,
          semanticLabel: semanticLabel,
        );
      },
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder({
    this.width,
    this.height,
    this.progress,
    this.showSpinner = true,
  });

  final double? width;
  final double? height;
  final double? progress;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    return Container(
      width: width,
      height: height,
      color: semantic.peachTint,
      alignment: Alignment.center,
      child: showSpinner
          ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2.2,
                color: semantic.terracottaAccent,
                backgroundColor: semantic.terracottaContainer,
              ),
            )
          : Icon(
              Icons.image_outlined,
              size: AppIconSize.md,
              color: semantic.terracottaAccent.withValues(alpha: 0.6),
            ),
    );
  }
}

class _BrandedFallback extends StatelessWidget {
  const _BrandedFallback({
    required this.icon,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final IconData icon;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    return Semantics(
      label: semanticLabel ?? 'Garden image unavailable',
      image: true,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              semantic.terracottaContainer,
              semantic.peachTint,
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: AppIconSize.xl,
          color: semantic.terracottaAccent,
        ),
      ),
    );
  }
}
