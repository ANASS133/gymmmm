import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/empty_state.dart';
import '../../history/data/history_providers.dart';
import '../../history/data/training_archive.dart';
import '../../history/presentation/session_detail_screen.dart';
import '../../levels/data/level_models.dart';
import '../../levels/data/level_providers.dart';
import '../../levels/presentation/level_hub_screen.dart';
import '../../levels/presentation/track_detail_screen.dart';
import '../data/exercise_analytics.dart';
import '../data/progress_providers.dart';
import 'exercise_selector.dart';
import 'performance_chart.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({
    super.key,
    this.initialExerciseKey,
    this.standalone = false,
  });
  final String? initialExerciseKey;
  final bool standalone;
  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen>
    with WidgetsBindingObserver {
  late String? _key = widget.initialExerciseKey;
  late ProgressRange _range = widget.initialExerciseKey == null
      ? ProgressRange.days90
      : ProgressRange.allTime;
  ProgressMetric _metric = ProgressMetric.weight;
  DateTime? _selectedDay;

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
    final content = ref
        .watch(trainingArchiveProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => EmptyState(
            icon: Icons.show_chart,
            title: 'Progress unavailable',
            message: 'Try loading your completed workouts again.',
            action: FilledButton(
              onPressed: () => ref.invalidate(trainingArchiveProvider),
              child: const Text('Retry'),
            ),
          ),
          data: (archive) {
            final exercises = analyticsExercises(archive);
            final colors = Theme.of(context).colorScheme;
            if (exercises.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'PROGRESS / BUILT BY YOU',
                    style: TextStyle(
                      color: colors.primary,
                      letterSpacing: 2,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your work, made visible.',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  const _MasteryTracksOverview(),
                  const SizedBox(height: 24),
                  const EmptyState(
                    icon: Icons.show_chart,
                    title: 'Every session builds the picture',
                    message: 'Complete a workout to see charts, personal records, and training volume. Your real results will appear here automatically.',
                  ),
                ],
              );
            }
            final exercise =
                exercises.where((e) => e.key == _key).firstOrNull ??
                exercises.first;
            final today = trainingDay(DateTime.now());
            final analytics = ref.watch(
              exerciseAnalyticsProvider((
                key: exercise.key,
                range: _range,
                day: today,
              )),
            );
            final periodVolume = ref.watch(
              periodVolumeProvider((range: _range, day: today)),
            );
            final metrics = analytics.metrics;
            final metric = metrics.contains(_metric)
                ? _metric
                : metrics.firstOrNull;
            final inspectPoints = metric == null
                ? analytics.points
                : analytics.points
                      .where((p) => p.value(metric) != null)
                      .toList();
            final selected =
                inspectPoints.where((p) => p.day == _selectedDay).firstOrNull ??
                inspectPoints.lastOrNull;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'PROGRESS / BUILT BY YOU',
                  style: TextStyle(
                    color: colors.primary,
                    letterSpacing: 2,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your work, made visible.',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 20),
                const _MasteryTracksOverview(),
                const SizedBox(height: 24),
                Text(
                  'EXERCISE ANALYTICS',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    letterSpacing: 2,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    leading: const Icon(Icons.search),
                    title: Text(exercise.name),
                    subtitle: Text(
                      '${exercise.equipment} / ${exercise.category}',
                    ),
                    trailing: const Icon(Icons.expand_more),
                    onTap: () async {
                      final key = await selectAnalyticsExercise(
                        context,
                        exercises,
                      );
                      if (key != null && mounted) {
                        setState(() {
                          _key = key;
                          _selectedDay = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final range in ProgressRange.values)
                      ChoiceChip(
                        label: Text(range.label),
                        selected: _range == range,
                        onSelected: (_) => setState(() {
                          _range = range;
                          _selectedDay = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _StatCard(
                  label: 'Period training volume / all exercises',
                  value: '${metricNumber(periodVolume)} kg x reps',
                  note: 'Logged load x reps; dumbbells remain per dumbbell. Completed sets in completed sessions only.',
                ),
                const SizedBox(height: 12),
                Text(
                  exercise.perDumbbell
                      ? 'Loads, volume, and estimated 1RM use the weight per dumbbell. Values are never doubled.'
                      : 'Bodyweight is not added to logged load. Assisted sets are excluded from weighted volume and estimated 1RM.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                if (analytics.performances.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No completed sets for this exercise in the selected period. Choose a wider date range or complete another session.',
                      ),
                    ),
                  )
                else ...[
                  if (metric == null)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Completed sets exist, but there are no numeric results to chart.',
                        ),
                      ),
                    ),
                  if (metric != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in metrics)
                                  ChoiceChip(
                                    label: Text(item.label),
                                    selected: metric == item,
                                    onSelected: (_) => setState(() {
                                      _metric = item;
                                      _selectedDay = null;
                                    }),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${metric.label} / ${metric.unit}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              metric == ProgressMetric.volume
                                  ? 'Daily sum of completed weighted sets.'
                                  : metric == ProgressMetric.assistance
                                  ? 'Lowest logged assistance per day; lower assistance is usually harder.'
                                  : 'Best completed value per training day.',
                            ),
                            const SizedBox(height: 24),
                            PerformanceChart(
                              points: analytics.points,
                              metric: metric,
                              onSelected: (point) {
                                if (_selectedDay != point.day) {
                                  setState(() => _selectedDay = point.day);
                                }
                              },
                            ),
                            if (metric == ProgressMetric.oneRm)
                              const Padding(
                                padding: EdgeInsets.only(top: 16),
                                child: Text(
                                  'Epley estimate for suitable free-weight compound lifts using 2-10 reps. Singles use recorded load. This is not a tested maximum.',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Personal records',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Records within the selected period. -- means no qualifying result.',
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width =
                          constraints.maxWidth < 340 ||
                              MediaQuery.textScalerOf(context).scale(1) > 1.3
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final entry in {
                            ProgressMetric.weight: 'Maximum weight',
                            ProgressMetric.reps: 'Maximum reps',
                            ProgressMetric.volume: 'Best session volume',
                            ProgressMetric.hold: 'Longest manual hold',
                            if (analytics.records[ProgressMetric.oneRm] != null)
                              ProgressMetric.oneRm: 'Best estimated 1RM',
                          }.entries)
                            SizedBox(
                              width: width,
                              child: _StatCard(
                                label: entry.value,
                                value:
                                    '${metricNumber(analytics.records[entry.key])} ${entry.key.unit}',
                                record: analytics.records[entry.key] != null,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'Exercise volume in period',
                    value: '${metricNumber(analytics.totalVolume)} kg x reps',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Current vs previous session',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (analytics.performances.length < 2)
                    const Text(
                      'Complete another session with this exercise to compare performance.',
                    )
                  else
                    _Comparison(
                      current: analytics.performances[0],
                      previous: analytics.performances[1],
                      metrics: metrics,
                    ),
                  const SizedBox(height: 24),
                  if (selected != null) ...[
                    Text(
                      'Inspect ${trainingDateLabel(selected.day)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap a chart point to inspect a different training day.',
                    ),
                    const SizedBox(height: 12),
                    for (final workout in selected.sessions)
                      Card(
                        child: ListTile(
                          title: Text(workout.session.name),
                          subtitle: Text(
                            trainingDateLabel(workout.session.completedAt!),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SessionDetailScreen(
                                sessionId: workout.session.id,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ],
            );
          },
        );
    return widget.standalone
        ? Scaffold(
            appBar: AppBar(title: const Text('Exercise progress')),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: content,
                ),
              ),
            ),
          )
        : content;
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    this.note,
    this.record = false,
  });
  final String label, value;
  final String? note;
  final bool record;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (record) ...[
            Icon(
              Icons.emoji_events_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 10),
          ],
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (note != null) ...[
            const SizedBox(height: 10),
            Text(note!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    ),
  );
}

class _Comparison extends StatelessWidget {
  const _Comparison({
    required this.current,
    required this.previous,
    required this.metrics,
  });
  final ExercisePerformance current, previous;
  final List<ProgressMetric> metrics;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current: ${trainingDateLabel(current.workout.session.completedAt!)}',
          ),
          Text(
            'Previous: ${trainingDateLabel(previous.workout.session.completedAt!)}',
          ),
          const SizedBox(height: 16),
          for (final metric in metrics)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${metric.label}: ${metricNumber(current.value(metric))} vs ${metricNumber(previous.value(metric))} ${metric.unit}'
                '${current.value(metric) != null && previous.value(metric) != null ? ' (${current.value(metric)! - previous.value(metric)! >= 0 ? '+' : ''}${metricNumber(current.value(metric)! - previous.value(metric)!)})' : ''}',
              ),
            ),
        ],
      ),
    ),
  );
}

class _MasteryTracksOverview extends ConsumerWidget {
  const _MasteryTracksOverview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    var totalPassed = 0;
    const totalLevels = 400;
    final trackSummaries = <({String id, String name, int passed})>[];

    for (final trackId in TrackIds.all) {
      final records =
          ref.watch(trackProgressStreamProvider(trackId)).value ?? const [];
      final passed = records.where((r) => r.isPassed).length;
      totalPassed += passed;
      trackSummaries.add((
        id: trackId,
        name: trackDisplayLabel(trackId),
        passed: passed,
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'MASTERY PROGRESSION ($totalPassed / $totalLevels LEVELS)',
                style: TextStyle(
                  color: colors.primary,
                  letterSpacing: 1.8,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LevelHubScreen()),
              ),
              icon: const Icon(Icons.military_tech_rounded, size: 16),
              label: const Text('All 5 Tracks'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in trackSummaries)
              SizedBox(
                width: 165,
                child: Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: item.passed > 0
                          ? colors.primary.withValues(alpha: 0.35)
                          : colors.outlineVariant.withValues(alpha: 0.2),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrackDetailScreen(trackId: item.id),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${item.passed}/80',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: item.passed / 80.0,
                              minHeight: 4,
                              backgroundColor: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.4),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
