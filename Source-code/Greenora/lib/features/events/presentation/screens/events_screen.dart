import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/events/presentation/widgets/event_card.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:greenora/models/garden_event.dart';
import 'package:material_ui/material_ui.dart';

/// Activities & Events screen separating Upcoming, Registered, and Completed
/// gardening events with confirmation dialogs and local persistence.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  Future<void> _confirmRegistrationChange(
    BuildContext context,
    WidgetRef ref,
    GardenEvent event,
    bool isRegistered,
  ) async {
    final notifier = ref.read(eventsProvider.notifier);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isRegistered ? 'Cancel registration?' : 'Confirm registration',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: Theme.of(dialogContext).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${event.dateLabel} • ${event.timeRange}',
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            Text(
              event.location,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isRegistered
                  ? 'Your reserved spot will be released for another grower.'
                  : 'Reserve your spot for this gardening event?',
              style: Theme.of(dialogContext).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(isRegistered ? 'Keep Spot' : 'Not Now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(isRegistered ? 'Cancel Spot' : 'Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    if (isRegistered) {
      notifier.cancelRegistration(event.id);
    } else {
      notifier.register(event.id);
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isRegistered
                ? 'Registration cancelled for ${event.title}.'
                : 'You are registered for ${event.title}!',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(eventsProvider);
    final notifier = ref.read(eventsProvider.notifier);
    final upcoming = ref.watch(upcomingEventsProvider);
    final registered = ref.watch(registeredEventsProvider);
    final completed = ref.watch(completedEventsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Activities & Events'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Registered (${registered.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Category filter bar shared across all 3 tabs
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: state.selectedCategory == null,
                            onSelected: (_) => notifier.selectCategory(null),
                          ),
                          for (final category in GardenEventCategory.values) ...[
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: Text(category.label),
                              selected: state.selectedCategory == category,
                              onSelected: (_) =>
                                  notifier.selectCategory(category),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _EventsListView(
                      key: const PageStorageKey<String>('upcoming_events_tab'),
                      events: upcoming,
                      rsvpIds: state.rsvpEventIds,
                      emptyMessage: 'No upcoming events match this category.',
                      onToggleRsvp: (event) => _confirmRegistrationChange(
                        context,
                        ref,
                        event,
                        state.rsvpEventIds.contains(event.id),
                      ),
                      theme: theme,
                    ),
                    _EventsListView(
                      key: const PageStorageKey<String>('registered_events_tab'),
                      events: registered,
                      rsvpIds: state.rsvpEventIds,
                      emptyMessage:
                          'You have not registered for any upcoming events yet.',
                      emptyIcon: Icons.event_available_outlined,
                      onToggleRsvp: (event) => _confirmRegistrationChange(
                        context,
                        ref,
                        event,
                        true,
                      ),
                      theme: theme,
                    ),
                    _EventsListView(
                      key: const PageStorageKey<String>('completed_events_tab'),
                      events: completed,
                      rsvpIds: state.rsvpEventIds,
                      emptyMessage: 'No completed events in this category yet.',
                      onToggleRsvp: (_) {},
                      theme: theme,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventsListView extends StatelessWidget {
  const _EventsListView({
    required this.events,
    required this.rsvpIds,
    required this.emptyMessage,
    required this.onToggleRsvp,
    required this.theme,
    this.emptyIcon = Icons.event_busy_rounded,
    super.key,
  });

  final List<GardenEvent> events;
  final Set<String> rsvpIds;
  final String emptyMessage;
  final IconData emptyIcon;
  final ValueChanged<GardenEvent> onToggleRsvp;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    if (events.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    emptyIcon,
                    size: AppIconSize.xl,
                    color: semantic.plumAccent,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    emptyMessage,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 700) {
                  const spacing = AppSpacing.lg;
                  final columns = constraints.maxWidth >= 1020 ? 3 : 2;
                  final cardWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final event in events)
                        SizedBox(
                          width: cardWidth,
                          child: EventCard(
                            event: event,
                            isJoined: rsvpIds.contains(event.id),
                            onToggleRsvp: () => onToggleRsvp(event),
                          ),
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    for (final event in events) ...[
                      EventCard(
                        event: event,
                        isJoined: rsvpIds.contains(event.id),
                        onToggleRsvp: () => onToggleRsvp(event),
                      ),
                      if (event != events.last)
                        const SizedBox(height: AppSpacing.lg),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
