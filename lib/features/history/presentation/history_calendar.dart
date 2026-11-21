import 'package:material_ui/material_ui.dart';

import '../../../core/theme/forge_theme.dart';
import '../data/training_archive.dart';

const _failedStatusColor = Colors.redAccent;
const _incompleteStatusColor = Color(0xFF8B949E);
const _neutralCustomColor = Color(0xFF79C0FF);

Color historyStatusColor(BuildContext context, WorkoutHistoryStatus status) {
  final primary = Theme.of(context).colorScheme.primary;
  return switch (status) {
    WorkoutHistoryStatus.passed => primary,
    WorkoutHistoryStatus.failed => _failedStatusColor,
    WorkoutHistoryStatus.incomplete => _incompleteStatusColor,
    WorkoutHistoryStatus.completed => _neutralCustomColor,
  };
}

IconData historyStatusIcon(WorkoutHistoryStatus status) => switch (status) {
  WorkoutHistoryStatus.passed => Icons.check_circle_rounded,
  WorkoutHistoryStatus.failed => Icons.cancel_rounded,
  WorkoutHistoryStatus.incomplete => Icons.timelapse_rounded,
  WorkoutHistoryStatus.completed => Icons.task_alt_rounded,
};

class HistoryCalendar extends StatelessWidget {
  const HistoryCalendar({
    super.key,
    required this.month,
    required this.groups,
    required this.selected,
    required this.onMonth,
    required this.onDay,
  });

  final DateTime month;
  final Map<DateTime, List<CompletedWorkout>> groups;
  final DateTime? selected;
  final ValueChanged<DateTime> onMonth, onDay;

  @override
  Widget build(BuildContext context) {
    final today = trainingDay(DateTime.now());
    final start = DateTime(month.year, month.month);
    final offset = start.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: ForgeTheme.panelColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: month.year <= 1970 && month.month == 1
                      ? null
                      : () => onMonth(DateTime(month.year, month.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    trainingDateLabel(start).substring(2),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: start.isBefore(DateTime(today.year, today.month))
                      ? () => onMonth(DateTime(month.year, month.month + 1))
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final name in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                  Expanded(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: offset + days,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                if (index < offset) return const SizedBox.shrink();
                final day = DateTime(
                  month.year,
                  month.month,
                  index - offset + 1,
                );
                final dayWorkouts = groups[day] ?? const <CompletedWorkout>[];
                final count = dayWorkouts.length;
                final chosen = day == selected;
                final primaryWorkoutStatus =
                    _dominantStatusForDay(dayWorkouts);
                final statusTint = primaryWorkoutStatus != null
                    ? historyStatusColor(context, primaryWorkoutStatus)
                    : colors.primary;

                return Semantics(
                  button: true,
                  selected: chosen,
                  label: _daySemanticsLabel(day, dayWorkouts),
                  child: Tooltip(
                    message: _dayTooltipMessage(day, dayWorkouts),
                    child: InkWell(
                      onTap: day.isAfter(today) ? null : () => onDay(day),
                      borderRadius: BorderRadius.circular(12),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: chosen
                              ? colors.primary
                              : count > 0
                              ? statusTint.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: chosen
                              ? Border.all(color: colors.primary, width: 1.5)
                              : day == today
                              ? Border.all(
                                  color: colors.primary.withValues(alpha: 0.6),
                                )
                              : count > 0
                              ? Border.all(
                                  color: statusTint.withValues(alpha: 0.32),
                                )
                              : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: count > 0 ? 7 : 0,
                              ),
                              child: Text(
                                '${day.day}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: count > 0 || chosen
                                      ? FontWeight.w800
                                      : FontWeight.w400,
                                  color: chosen
                                      ? colors.onPrimary
                                      : day.isAfter(today)
                                      ? colors.onSurfaceVariant.withValues(
                                          alpha: 0.4,
                                        )
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                            if (count > 0)
                              Positioned(
                                bottom: 4,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final workout
                                        in dayWorkouts.take(4))
                                      Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: historyStatusColor(
                                            context,
                                            workout.status,
                                          ),
                                          border: chosen
                                              ? Border.all(
                                                  color: colors.onPrimary,
                                                  width: 0.8,
                                                )
                                              : null,
                                        ),
                                      ),
                                    if (count > 4)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 1),
                                        child: Text(
                                          '+',
                                          style: TextStyle(
                                            fontSize: 8,
                                            fontWeight: FontWeight.w800,
                                            color: chosen
                                                ? colors.onPrimary
                                                : colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _LegendItem(
                  color: colors.primary,
                  label: 'Passed',
                ),
                const _LegendItem(
                  color: _failedStatusColor,
                  label: 'Failed',
                ),
                const _LegendItem(
                  color: _incompleteStatusColor,
                  label: 'Incomplete',
                ),
                const _LegendItem(
                  color: _neutralCustomColor,
                  label: 'Completed (Custom)',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static WorkoutHistoryStatus? _dominantStatusForDay(
    List<CompletedWorkout> workouts,
  ) {
    if (workouts.isEmpty) return null;
    if (workouts.length == 1) return workouts.first.status;
    // When multiple workouts exist on the same date, individual dots show
    // every workout's exact status; cell tint reflects the primary outcome.
    if (workouts.any((w) => w.status == WorkoutHistoryStatus.passed)) {
      return WorkoutHistoryStatus.passed;
    }
    if (workouts.any((w) => w.status == WorkoutHistoryStatus.failed)) {
      return WorkoutHistoryStatus.failed;
    }
    if (workouts.any((w) => w.status == WorkoutHistoryStatus.completed)) {
      return WorkoutHistoryStatus.completed;
    }
    return WorkoutHistoryStatus.incomplete;
  }

  static String _daySemanticsLabel(
    DateTime day,
    List<CompletedWorkout> workouts,
  ) {
    if (workouts.isEmpty) {
      return '${trainingDateLabel(day)}, 0 workouts';
    }
    final statusSummary = workouts.map((w) => w.status.label).join(', ');
    return '${trainingDateLabel(day)}, ${workouts.length} workouts ($statusSummary)';
  }

  static String _dayTooltipMessage(
    DateTime day,
    List<CompletedWorkout> workouts,
  ) {
    if (workouts.isEmpty) return '${trainingDateLabel(day)}: No workouts';
    final lines = [
      for (final w in workouts) '${w.cleanWorkoutTitle} (${w.status.label})',
    ];
    return '${trainingDateLabel(day)}:\n${lines.join('\n')}';
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
