import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/events/presentation/widgets/event_card.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:greenora/models/garden_event.dart';
import 'package:material_ui/material_ui.dart';

/// Activities & Events screen separating Upcoming and Completed gardening
/// events with cover photos, dates, times, locations, and descriptions.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(eventsProvider);
    final notifier = ref.read(eventsProvider.notifier);
    final upcoming = ref.watch(upcomingEventsProvider);
    final completed = ref.watch(completedEventsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Activities & Events'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Category filter bar shared across both tabs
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
                      onToggleRsvp: (event) {
                        final wasJoined = state.rsvpEventIds.contains(event.id);
                        notifier.toggleRsvp(event.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                wasJoined
                                    ? 'Cancelled RSVP for ${event.title}.'
                                    : 'Spot reserved for ${event.title}!',
                              ),
                            ),
                          );
                      },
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
    super.key,
  });

  final List<GardenEvent> events;
  final Set<String> rsvpIds;
  final String emptyMessage;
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
                    Icons.event_busy_rounded,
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
