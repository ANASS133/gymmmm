import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/forge_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/history_providers.dart';
import '../data/training_archive.dart';
import 'history_calendar.dart';
import 'session_detail_screen.dart';

const _autoSkipAccent = Color(0xFFF5B731);

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with WidgetsBindingObserver {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _day;
  HistoryFilter _filter = HistoryFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ref.watch(trainingArchiveProvider).when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => EmptyState(
        icon: Icons.history,
        title: 'History unavailable',
        message: 'Try loading your saved workouts again.',
        action: FilledButton(
          onPressed: () => ref.invalidate(trainingArchiveProvider),
          child: const Text('Retry'),
        ),
      ),
      data: (archive) {
        final groups = archive.byDayForHistory(filter: _filter);
        final filtered = archive.filterHistory(
          filter: _filter,
          day: _day,
        );

        return ListView(
          key: const PageStorageKey('forge_history_scroll'),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text(
              'YOUR TRAINING RECORD',
              style: TextStyle(
                color: colors.primary,
                letterSpacing: 2,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Workout history',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),

            // Compact Filters: All, Gym, Home, Passed, Failed
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final filter in HistoryFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          filter.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _filter == filter
                                ? colors.onPrimary
                                : colors.onSurface,
                          ),
                        ),
                        selected: _filter == filter,
                        selectedColor: colors.primary,
                        backgroundColor: ForgeTheme.panelColor(context),
                        side: BorderSide(
                          color: _filter == filter
                              ? colors.primary
                              : colors.outlineVariant.withValues(alpha: 0.25),
                        ),
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Existing Calendar Component with Status Indicators
            HistoryCalendar(
              month: _month,
              groups: groups,
              selected: _day,
              onMonth: (month) => setState(() {
                _month = month;
                if (_day != null &&
                    (_day!.year != month.year || _day!.month != month.month)) {
                  _day = null;
                }
              }),
              onDay: (day) => setState(() {
                _day = _day == day ? null : day;
              }),
            ),
            const SizedBox(height: 20),

            // Day Details Header or Filtered List Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _day != null
                            ? 'DAY DETAILS • ${trainingDateLabel(_day!).toUpperCase()}'
                            : 'RECORDED SESSIONS',
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _day != null
                            ? '${filtered.length} ${filtered.length == 1 ? 'workout' : 'workouts'} on ${trainingDateLabel(_day!)}'
                            : '${filtered.length} recorded ${filtered.length == 1 ? 'workout' : 'workouts'}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_day != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _day = null),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('All dates'),
                  )
                else if (_filter != HistoryFilter.all)
                  TextButton(
                    onPressed: () =>
                        setState(() => _filter = HistoryFilter.all),
                    child: const Text('Reset filter'),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: ForgeTheme.panelColor(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 32,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _day != null
                          ? 'No workouts recorded on ${trainingDateLabel(_day!)}.'
                          : archive.historyWorkouts.isEmpty
                          ? 'Your training story starts here.'
                          : 'No workouts match the "${_filter.label}" filter.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _day != null
                          ? 'Select another highlighted date on the calendar or tap "All dates".'
                          : 'Recorded workout sessions appear here automatically.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

            for (final workout in filtered)
              _HistoryWorkoutCard(
                key: ValueKey('history-${workout.session.id}'),
                workout: workout,
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        SessionDetailScreen(sessionId: workout.session.id),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HistoryWorkoutCard extends StatelessWidget {
  const _HistoryWorkoutCard({
    super.key,
    required this.workout,
    required this.onTap,
  });

  final CompletedWorkout workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = workout.status;
    final statusColor = historyStatusColor(context, status);
    final statusIcon = historyStatusIcon(status);
    final trackLabel = workout.trackDisplayName;
    final levelNum = workout.levelNumber;
    final skippedNums = workout.autoSkippedLevelNumbers;
    final successfulSets = workout.successfulSetsCount;
    final totalSets = workout.totalPrescribedSets;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: ForgeTheme.panelColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.32),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            workout.cleanWorkoutTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            status.label.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          trainingDateLabel(workout.effectiveDate),
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (trackLabel != null || levelNum != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              [
                                if (trackLabel != null) trackLabel,
                                if (levelNum != null) 'Level $levelNum',
                              ].join(' • '),
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '$successfulSets / $totalSets successful sets • ${workout.exercises.length} ${workout.exercises.length == 1 ? 'exercise' : 'exercises'}',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (skippedNums.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _autoSkipAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _autoSkipAccent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.fast_forward_rounded,
                              size: 14,
                              color: _autoSkipAccent,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                '${skippedNums.length} ${skippedNums.length == 1 ? 'level' : 'levels'} auto-skipped (${skippedNums.length == 1 ? 'Level ${skippedNums.first}' : 'Levels ${skippedNums.join(', ')}'})',
                                style: const TextStyle(
                                  color: _autoSkipAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
