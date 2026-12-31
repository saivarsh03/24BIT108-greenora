import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive row/grid of rounded quick-action tiles.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    required this.actions,
    required this.onActionTap,
    super.key,
  });

  final List<QuickActionItem> actions;
  final ValueChanged<QuickActionItem> onActionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.appColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 500 ? actions.length : 4;
        const spacing = AppSpacing.sm;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final action in actions)
              SizedBox(
                width: itemWidth,
                child: Card(
                  child: InkWell(
                    onTap: () => onActionTap(action),
                    borderRadius: AppRadius.lgAll,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: action.usePlumAccent
                                  ? semantic.plumContainer
                                  : semantic.peachTint,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              action.icon,
                              size: AppIconSize.sm,
                              color: action.usePlumAccent
                                  ? semantic.plumAccent
                                  : semantic.terracottaAccent,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            action.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
