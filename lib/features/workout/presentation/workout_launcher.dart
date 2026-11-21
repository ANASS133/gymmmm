import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../levels/data/gym_weight_progression.dart';
import '../../levels/data/level_loader.dart';
import '../../levels/data/level_models.dart';
import '../../levels/data/level_providers.dart';
import '../../levels/data/level_repository.dart';
import '../../levels/presentation/baseline_setup_sheet.dart';
import '../../levels/presentation/track_detail_screen.dart';
import '../../program/data/default_program.dart';
import '../../program/data/program_providers.dart';
import '../../program/presentation/program_actions.dart';
import '../data/workout_providers.dart';
import '../data/workout_repository.dart';
import 'workout_session_screen.dart';

/// Resolves the current active (first unlocked & unpassed) level for a track.
LevelDefinition? resolveActiveTrackLevel(
  TrackDefinition track,
  List<LevelProgressRecord> progressList,
) {
  if (track.levels.isEmpty) return null;
  final map = {for (final p in progressList) p.levelId: p};
  for (final lvl in track.levels) {
    final p = map[lvl.id];
    final unlocked = p?.isUnlocked ?? (lvl.number == 1);
    final passed = p?.isPassed ?? false;
    if (unlocked && !passed) return lvl;
  }
  return track.levels.last;
}

/// Resumes an active [WorkoutSession]. If it belongs to a mastery track level,
/// restores the original track and level context so finishing the resumed
/// workout executes full mastery evaluation and Smart Level Skipping.
Future<void> resumeActiveWorkout(
  BuildContext context,
  WidgetRef ref, {
  required WorkoutSession active,
}) async {
  final masteryCtx = LevelRepository.extractMasteryContext(active);
  if (masteryCtx != null) {
    final loadResult =
        await ref.read(trackLoaderProvider(masteryCtx.trackId).future);
    if (!context.mounted) return;
    if (loadResult is TrackLoaded) {
      final track = loadResult.track;
      final level =
          track.getLevelById(masteryCtx.levelId) ??
          track.getLevelByNumber(masteryLevelNumberForSession(active) ?? 1);
      if (level != null) {
        await launchOrRepeatMasteryLevel(
          context,
          ref,
          track: track,
          level: level,
          existingSessionId: active.id,
        );
        return;
      }
    }
  }

  await Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => WorkoutSessionScreen(sessionId: active.id),
    ),
  );
}

/// Launches either a mastery-track level session (with shared baseline &
/// equipment validation and Smart Level Skipping finalization) or a standard
/// template workout (such as Friday's Light Calisthenics Technique + Core).
Future<void> launchScheduledWorkout(
  BuildContext context,
  WidgetRef ref, {
  required WorkoutTemplate template,
}) async {
  final trackId = trackIdForTemplate(template.name, template.notes);
  final isTechnique = isTechniqueTemplate(template.name, template.notes);

  if (trackId != null && !isTechnique) {
    final loadResult = await ref.read(trackLoaderProvider(trackId).future);
    if (!context.mounted) return;
    if (loadResult is TrackLoaded) {
      final track = loadResult.track;
      final progressList =
          ref.read(trackProgressStreamProvider(trackId)).value ??
          await ref
              .read(levelRepositoryProvider)
              .watchTrackProgress(trackId)
              .first;
      if (!context.mounted) return;
      final level = resolveActiveTrackLevel(track, progressList);
      if (level != null) {
        await launchOrRepeatMasteryLevel(
          context,
          ref,
          track: track,
          level: level,
        );
        return;
      }
    }
  }

  // Non-mastery / Friday technique session: never unlocks mastery levels.
  final sessionId = await ref.read(workoutRepositoryProvider).start(template.id);
  if (!context.mounted) return;
  await Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => WorkoutSessionScreen(sessionId: sessionId),
    ),
  );
}

class WorkoutLauncher extends ConsumerStatefulWidget {
  const WorkoutLauncher({super.key});
  @override
  ConsumerState<WorkoutLauncher> createState() => _WorkoutLauncherState();
}

class _WorkoutLauncherState extends ConsumerState<WorkoutLauncher> {
  bool _opening = false;
  late int _selectedWeekday = DateTime.now().weekday;

  Future<void> _open({
    WorkoutTemplate? template,
    WorkoutSession? activeSession,
  }) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      if (activeSession != null) {
        await resumeActiveWorkout(context, ref, active: activeSession);
      } else if (template != null) {
        await launchScheduledWorkout(context, ref, template: template);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  static Set<int> _completedWeekdaysThisWeek(List<WorkoutSession> completed) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final days = <int>{};
    for (final s in completed) {
      final completedAt = s.completedAt?.toLocal();
      if (completedAt == null) continue;
      final day = DateTime(
        completedAt.year,
        completedAt.month,
        completedAt.day,
      );
      if (!day.isBefore(weekStart) && day.isBefore(weekEnd)) {
        days.add(day.weekday);
      }
    }
    return days;
  }

  @override
  Widget build(BuildContext context) => ref
      .watch(activeSessionProvider)
      .when(
        loading: () => const Text('Loading workout status...'),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(activeSessionProvider),
          child: const Text('Retry workout status'),
        ),
        data: (active) {
          if (active != null) {
            final workout = ref.watch(workoutSessionProvider(active.id));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IN PROGRESS',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 2,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  active.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  workout.asData?.value == null
                      ? 'Your unfinished workout is saved on this device.'
                      : '${workout.asData!.value!.completedCount} / ${workout.asData!.value!.sets.length} sets completed',
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _opening
                      ? null
                      : () => _open(activeSession: active),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(_opening ? 'Opening...' : 'Resume workout'),
                ),
              ],
            );
          }
          return ref
              .watch(programProvider)
              .when(
                loading: () => const Text('Loading scheduled workout...'),
                error: (_, _) => TextButton(
                  onPressed: () => ref.invalidate(programProvider),
                  child: const Text('Retry program'),
                ),
                data: (program) {
                  final todayWeekday = DateTime.now().weekday;
                  final weekday = _selectedWeekday;
                  final today = program.templateForDay(weekday);
                  final dayMeta = forgeWeeklyDayMetadata[weekday];
                  final trackId = today == null
                      ? null
                      : trackIdForTemplate(today.name, today.notes);
                  final isTechnique =
                      today != null &&
                      isTechniqueTemplate(today.name, today.notes);
                  final location = today == null
                      ? 'Rest'
                      : locationForTemplate(today.name, today.notes);
                  final colors = Theme.of(context).colorScheme;
                  final completedSessions =
                      ref.watch(completedSessionsProvider).asData?.value ??
                      const <WorkoutSession>[];
                  final completedWeekdays = _completedWeekdaysThisWeek(
                    completedSessions,
                  );
                  final baselines = ref.watch(exerciseBaselineMapProvider);

                  LevelDefinition? activeLevel;
                  ResolvedLevelTargets? resolvedTargets;
                  if (trackId != null && !isTechnique) {
                    final loaded = ref.watch(trackLoaderProvider(trackId)).value;
                    final progress =
                        ref.watch(trackProgressStreamProvider(trackId)).value ??
                        const [];
                    if (loaded is TrackLoaded) {
                      activeLevel = resolveActiveTrackLevel(
                        loaded.track,
                        progress,
                      );
                      if (activeLevel != null) {
                        resolvedTargets = GymWeightProgression.resolveLevel(
                          activeLevel,
                          baselines,
                        );
                      }
                    }
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Compact 7-day horizontal pill selector with persisted completion indicators
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var d = 1; d <= 7; d++)
                              () {
                                final isSelected = d == weekday;
                                final isToday = d == todayWeekday;
                                final isCompleted =
                                    completedWeekdays.contains(d);
                                final isScheduled =
                                    program.templateForDay(d) != null;

                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Tooltip(
                                    message: isCompleted
                                        ? '${weekdays[d - 1]}: Completed this week'
                                        : isScheduled
                                        ? '${weekdays[d - 1]}: Scheduled'
                                        : '${weekdays[d - 1]}: Rest day',
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () =>
                                          setState(() => _selectedWeekday = d),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? colors.primary
                                              : isCompleted
                                              ? colors.primary.withValues(
                                                  alpha: 0.14,
                                                )
                                              : colors.surfaceContainerHighest
                                                    .withValues(alpha: 0.4),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: isToday && !isSelected
                                              ? Border.all(
                                                  color: colors.primary
                                                      .withValues(alpha: 0.7),
                                                )
                                              : isCompleted && !isSelected
                                              ? Border.all(
                                                  color: colors.primary
                                                      .withValues(alpha: 0.35),
                                                )
                                              : null,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              weekdays[d - 1]
                                                  .substring(0, 3)
                                                  .toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: isSelected
                                                    ? colors.onPrimary
                                                    : isCompleted
                                                    ? colors.primary
                                                    : colors.onSurfaceVariant,
                                              ),
                                            ),
                                            if (isCompleted) ...[
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.check_circle_rounded,
                                                size: 12,
                                                color: isSelected
                                                    ? colors.onPrimary
                                                    : colors.primary,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${weekdays[weekday - 1].toUpperCase()} • ${location.toUpperCase()}',
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          if (completedWeekdays.contains(weekday))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 12,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'COMPLETED THIS WEEK',
                                    style: TextStyle(
                                      color: colors.primary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (activeLevel != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'LEVEL ${activeLevel.number} / 80',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            )
                          else if (isTechnique)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest
                                    .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'TECHNIQUE SESSION',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        today?.name ?? 'Rest & Recovery',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (today != null &&
                          dayMeta?.coreSessionLabel != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          dayMeta!.coreSessionLabel!,
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        today == null
                            ? 'Recovery day — no workout scheduled.'
                            : activeLevel != null
                            ? '${activeLevel.title} • ${activeLevel.exercises.length} exercises'
                            : '${program.entriesFor(today.id).length} exercises / ready when you are',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      if (resolvedTargets != null) ...[
                        const SizedBox(height: 10),
                        for (final ex in resolvedTargets.exercises.take(4))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '• ${ex.exercise.name}: ${ex.targetSummary}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        if (resolvedTargets
                            .equipmentWarningExercises
                            .isNotEmpty) ...[
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: () => showBaselineSetupSheet(
                              context,
                              exercises: [
                                for (final r
                                    in resolvedTargets!
                                        .equipmentWarningExercises)
                                  r.exercise,
                              ],
                              existingBaselines: baselines,
                              title: 'Adjust Equipment or Baseline',
                              subtitle:
                                  'Customize your available gym weights or adjust your working baseline for future attempts.',
                              initiallyShowEquipmentRules: true,
                            ),
                            icon: const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: Color(0xFFF5B731),
                            ),
                            label: const Text(
                              'Configure Equipment / Baseline',
                              style: TextStyle(
                                color: Color(0xFFF5B731),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                      if (today != null) ...[
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _opening
                              ? null
                              : () => _open(template: today),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(
                            _opening
                                ? 'Starting...'
                                : activeLevel != null
                                ? 'Start Level ${activeLevel.number}'
                                : 'Start workout',
                          ),
                        ),
                      ],
                    ],
                  );
                },
              );
        },
      );
}
