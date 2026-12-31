import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable image container supporting bundled assets with graceful fallback.
class AppImage extends StatelessWidget {
  const AppImage({
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.width,
    this.height,
    this.semanticLabel,
    this.fallbackIcon = Icons.local_florist_rounded,
    super.key,
  });

  final String assetPath;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    final image = Image.asset(
      assetPath,
      fit: fit,
      width: width,
      height: height,
      semanticLabel: semanticLabel,
      errorBuilder: (context, error, stackTrace) {
        return Container(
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
            fallbackIcon,
            size: AppIconSize.xl,
            color: semantic.terracottaAccent,
          ),
        );
      },
    );

    if (borderRadius == null) {
      return image;
    }

    return ClipRRect(
      borderRadius: borderRadius!,
      child: image,
    );
  }
}
