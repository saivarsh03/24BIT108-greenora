import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Upcoming workshops and community events list with RSVP toggle buttons.
class UpcomingEventsSection extends StatelessWidget {
  const UpcomingEventsSection({
    required this.events,
    required this.rsvpIds,
    required this.onToggleRsvp,
    super.key,
  });

  final List<UpcomingEvent> events;
  final Set<String> rsvpIds;
  final ValueChanged<String> onToggleRsvp;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: [
              Icon(
                Icons.event_busy_rounded,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'No upcoming events match your search.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 760;
        if (!useTwoColumns) {
          return Column(
            children: [
              for (final event in events) ...[
                _EventCard(
                  event: event,
                  isJoined: rsvpIds.contains(event.id),
                  onToggleRsvp: () => onToggleRsvp(event.id),
                ),
                if (event != events.last)
                  const SizedBox(height: AppSpacing.md),
              ],
            ],
          );
        }

        const spacing = AppSpacing.md;
        final cardWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final event in events)
              SizedBox(
                width: cardWidth,
                child: _EventCard(
                  event: event,
                  isJoined: rsvpIds.contains(event.id),
                  onToggleRsvp: () => onToggleRsvp(event.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.isJoined,
    required this.onToggleRsvp,
  });

  final UpcomingEvent event;
  final bool isJoined;
  final VoidCallback onToggleRsvp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Card(
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: semantic.peachTint,
                borderRadius: AppRadius.mdAll,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.dateMonth,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.terracottaAccent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    event.dateDay,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${event.time} • ${event.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${event.category} • ${event.spotsLeft} spots left',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.plumAccent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            isJoined
                ? OutlinedButton(
                    onPressed: onToggleRsvp,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(64, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      side: BorderSide(color: semantic.plumAccent),
                      foregroundColor: semantic.plumAccent,
                    ),
                    child: const Text('Going'),
                  )
                : FilledButton(
                    onPressed: onToggleRsvp,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                    ),
                    child: const Text('RSVP'),
                  ),
          ],
        ),
      ),
    );
  }
}
