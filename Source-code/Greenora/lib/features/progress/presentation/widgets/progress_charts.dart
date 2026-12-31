import 'dart:math' as math;

import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/progress/providers/progress_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Hero card featuring a Material 3 radial progress ring painted with
/// Terracotta and Dusty Peach tokens.
class OverallProgressRingCard extends StatelessWidget {
  const OverallProgressRingCard({
    required this.summary,
    super.key,
  });

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final percent = (summary.overallProgress * 100).round();

    return Card(
      color: colors.primaryContainer.withValues(alpha: 0.7),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            SizedBox(
              width: 108,
              height: 108,
              child: CustomPaint(
                painter: _ProgressRingPainter(
                  progress: summary.overallProgress,
                  trackColor: colors.surfaceContainerLowest,
                  progressColor: colors.primary,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percent%',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Overall',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.terracottaAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Growing Momentum',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${summary.unlockedAchievementsCount} of ${summary.achievements.length} badges unlocked across gardens, guides, events, and daily tasks.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 12) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

/// 7-day activity bar chart rendered cleanly using [CustomPaint].
class WeeklyActivityBarChart extends StatelessWidget {
  const WeeklyActivityBarChart({
    required this.points,
    super.key,
  });

  final List<DailyActivityPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.appColors;
    final maxValue = points.fold<double>(
      1,
      (prev, item) => item.value > prev ? item.value : prev,
    );

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Weekly Activity',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  'Last 7 days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: semantic.plumAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < points.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              points[i].value.round().toString(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              height: (points[i].value / maxValue) * 72 + 8,
                              decoration: BoxDecoration(
                                color: i == points.length - 1
                                    ? theme.colorScheme.primary
                                    : (i.isEven
                                        ? semantic.terracottaContainer
                                        : semantic.plumContainer),
                                borderRadius: AppRadius.smAll,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              points[i].dayLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: i == points.length - 1
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: i == points.length - 1
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal breakdown bars across all 4 tracked Greenora pillars.
class ProgressBreakdownCard extends StatelessWidget {
  const ProgressBreakdownCard({
    required this.summary,
    super.key,
  });

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            _BreakdownRow(
              label: 'Joined Gardens',
              valueLabel:
                  '${summary.joinedGardensCount} / ${summary.totalGardensCount}',
              ratio: summary.gardensRatio,
              color: themeColor(context, usePlum: false),
            ),
            const SizedBox(height: AppSpacing.md),
            _BreakdownRow(
              label: 'Learning Steps',
              valueLabel:
                  '${summary.completedStepsCount} / ${summary.totalStepsCount}',
              ratio: summary.lessonsRatio,
              color: semantic.plumAccent,
            ),
            const SizedBox(height: AppSpacing.md),
            _BreakdownRow(
              label: 'Registered Events',
              valueLabel:
                  '${summary.registeredEventsCount} / ${summary.totalUpcomingEventsCount}',
              ratio: summary.eventsRatio,
              color: themeColor(context, usePlum: false),
            ),
            const SizedBox(height: AppSpacing.md),
            _BreakdownRow(
              label: 'Gardening Tasks',
              valueLabel:
                  '${summary.completedTasksCount} / ${summary.totalTasksCount}',
              ratio: summary.tasksRatio,
              color: semantic.plumAccent,
            ),
          ],
        ),
      ),
    );
  }

  Color themeColor(BuildContext context, {required bool usePlum}) {
    final semantic = context.appColors;
    return usePlum ? semantic.plumAccent : Theme.of(context).colorScheme.primary;
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.valueLabel,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: theme.textTheme.labelLarge),
            ),
            Text(
              '$valueLabel ($pct%)',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppRadius.pillAll,
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainer,
            color: color,
          ),
        ),
      ],
    );
  }
}
