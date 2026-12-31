import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a consistent floating Greenora snackbar with optional action.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final theme = Theme.of(context);
  final messenger = ScaffoldMessenger.of(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? theme.colorScheme.error : null,
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              size: AppIconSize.sm,
              color: isError
                  ? theme.colorScheme.onError
                  : theme.snackBarTheme.actionTextColor,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: isError
                    ? theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onError,
                      )
                    : null,
              ),
            ),
          ],
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                onPressed: onAction,
              )
            : null,
      ),
    );
}
