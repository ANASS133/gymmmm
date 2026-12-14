import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/forge_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../workout/data/exercise_swap_catalog.dart';
import '../../workout/data/workout_exercise_rules.dart';
import '../data/history_providers.dart';
import '../data/training_archive.dart';
import 'history_calendar.dart';

const _autoSkipAccent = Color(0xFFF5B731);

class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.sessionId});
  final int sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Workout details')),
      body: SafeArea(
        child: ref.watch(trainingArchiveProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => EmptyState(
            icon: Icons.history,
            title: 'Session unavailable',
            message: 'Try loading your workout history again.',
            action: FilledButton(
              onPressed: () => ref.invalidate(trainingArchiveProvider),
              child: const Text('Retry'),
            ),
          ),
          data: (archive) {
            final workout = archive.session(sessionId);
            if (workout == null) {
              return const EmptyState(
                icon: Icons.history,
                title: 'Session no longer exists',
                message: 'Return to History to choose another workout.',
              );
            }

            final status = workout.status;
            final statusColor = historyStatusColor(context, status);
            final statusIcon = historyStatusIcon(status);
            final trackLabel = workout.trackDisplayName;
            final levelNum = workout.levelNumber;
            final skippedNums = workout.autoSkippedLevelNumbers;
            final nextUnlocked = workout.nextUnlockedLevelNumber;
            final successfulSets = workout.successfulSetsCount;
            final failedSets = workout.failedSetsCount;
            final pendingSets = workout.pendingSetsCount;
            final totalSets = workout.totalPrescribedSets;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    // 1. Read-Only Workout Summary Header Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: ForgeTheme.panelColor(context),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  statusIcon,
                                  color: statusColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (trackLabel != null || levelNum != null)
                                      Text(
                                        [
                                          if (trackLabel != null)
                                            trackLabel.toUpperCase(),
                                          if (levelNum != null)
                                            'LEVEL $levelNum / 80',
                                        ].join(' • '),
                                        style: TextStyle(
                                          color: colors.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                    Text(
                                      workout.cleanWorkoutTitle,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: statusColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  status.label.toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: [
                              _MetaPill(
                                icon: Icons.event_rounded,
                                label: trainingDateLabel(workout.effectiveDate),
                              ),
                              _MetaPill(
                                icon: Icons.checklist_rounded,
                                label:
                                    '$successfulSets / $totalSets successful sets',
                              ),
                              _MetaPill(
                                icon: Icons.fitness_center_rounded,
                                label:
                                    '${workout.exercises.length} ${workout.exercises.length == 1 ? 'exercise' : 'exercises'}',
                              ),
                            ],
                          ),
                          if (failedSets > 0 || pendingSets > 0) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _SetCountBadge(
                                  label: '$successfulSets Passed',
                                  color: colors.primary,
                                ),
                                if (failedSets > 0)
                                  _SetCountBadge(
                                    label: '$failedSets Failed',
                                    color: Colors.redAccent,
                                  ),
                                if (pendingSets > 0)
                                  const _SetCountBadge(
                                    label:
                                        'Pending / Missing performance present',
                                    color: Color(0xFF8B949E),
                                  ),
                              ],
                            ),
                          ],
                          if (workout.attempt != null &&
                              workout.attempt!.evaluationNotes
                                  .trim()
                                  .isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              'Evaluation: ${workout.attempt!.evaluationNotes}',
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // 2. Smart Skipping History / Mastery Progression Card
                    if (workout.isMastery &&
                        (skippedNums.isNotEmpty ||
                            status == WorkoutHistoryStatus.passed)) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: skippedNums.isNotEmpty
                              ? _autoSkipAccent.withValues(alpha: 0.08)
                              : ForgeTheme.panelColor(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: skippedNums.isNotEmpty
                                ? _autoSkipAccent.withValues(alpha: 0.4)
                                : colors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  skippedNums.isNotEmpty
                                      ? Icons.fast_forward_rounded
                                      : Icons.military_tech_rounded,
                                  size: 18,
                                  color: skippedNums.isNotEmpty
                                      ? _autoSkipAccent
                                      : colors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    skippedNums.isNotEmpty
                                        ? 'SMART LEVEL SKIPPING ACHIEVEMENT'
                                        : 'MASTERY LEVEL PROGRESSION',
                                    style: TextStyle(
                                      color: skippedNums.isNotEmpty
                                          ? _autoSkipAccent
                                          : colors.primary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              [
                                if (trackLabel != null) trackLabel,
                                if (levelNum != null) 'Level $levelNum',
                              ].join(' — '),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (levelNum != null)
                              _ProgressionLine(
                                label: 'Completed',
                                value: 'Level $levelNum',
                                valueColor: colors.primary,
                              ),
                            _ProgressionLine(
                              label: 'Auto-skipped',
                              value: skippedNums.isEmpty
                                  ? 'None'
                                  : skippedNums.length == 1
                                  ? 'Level ${skippedNums.first}'
                                  : 'Levels ${skippedNums.join(', ')}',
                              valueColor: skippedNums.isNotEmpty
                                  ? _autoSkipAccent
                                  : colors.onSurfaceVariant,
                            ),
                            _ProgressionLine(
                              label: 'Next unlocked',
                              value: nextUnlocked != null
                                  ? 'Level $nextUnlocked'
                                  : 'Track Mastered (Level 80)',
                              valueColor: colors.onSurface,
                            ),
                            if (workout.attempt != null)
                              _ProgressionLine(
                                label: 'Qualifying attempt',
                                value:
                                    'Attempt #${workout.attempt!.id} • ${workout.cleanWorkoutTitle} (${trainingDateLabel(workout.effectiveDate)})',
                                valueColor: colors.onSurfaceVariant,
                              ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Text(
                      'EXERCISES & RECORDED SETS',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 3. Detailed Exercise & Set Breakdown (Original Target Snapshots vs Actual Results)
                    for (final exercise in workout.exercises)
                      _HistoricalExerciseCard(
                        exercise: exercise,
                        sets: workout.setsFor(exercise.id),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: colors.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SetCountBadge extends StatelessWidget {
  const _SetCountBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProgressionLine extends StatelessWidget {
  const _ProgressionLine({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoricalExerciseCard extends StatelessWidget {
  const _HistoricalExerciseCard({
    required this.exercise,
    required this.sets,
  });

  final SessionExercise exercise;
  final List<SessionSet> sets;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final perDumbbell = usesDumbbells(exercise);
    final swapInfo = ExerciseSwapInfo.tryParse(exercise.notes);
    final passedCount = sets
        .where(
          (s) => evaluateHistoricalSet(exercise, s) == SetEvaluationStatus.passed,
        )
        .length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ForgeTheme.panelColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      swapInfo != null
                          ? '${swapInfo.originalName} → ${exercise.name} (Substituted)'
                          : exercise.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${exercise.equipment} • ${exercise.category}${perDumbbell ? ' • Dumbbell load per hand' : ''}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: passedCount == sets.length && sets.isNotEmpty
                      ? colors.primary.withValues(alpha: 0.14)
                      : colors.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$passedCount / ${sets.length} sets passed',
                  style: TextStyle(
                    color: passedCount == sets.length && sets.isNotEmpty
                        ? colors.primary
                        : colors.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < sets.length; i++)
            _HistoricalSetRow(
              index: i,
              totalSets: sets.length,
              exercise: exercise,
              set: sets[i],
            ),
        ],
      ),
    );
  }
}

class _HistoricalSetRow extends StatelessWidget {
  const _HistoricalSetRow({
    required this.index,
    required this.totalSets,
    required this.exercise,
    required this.set,
  });

  final int index;
  final int totalSets;
  final SessionExercise exercise;
  final SessionSet set;

  static String _fmtKg(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  String _prescribedTargetSummary() {
    final perDumbbell = usesDumbbells(exercise);
    final isWeightedCalisthenics =
        !usesExternalLoad(exercise) &&
        !usesAssistance(exercise, set) &&
        (set.targetWeightKg != null && set.targetWeightKg! > 0);

    final parts = <String>[
      if (set.targetReps != null)
        '${set.targetReps}${set.targetRepsMax != null && set.targetRepsMax != set.targetReps ? '–${set.targetRepsMax}' : ''} reps',
      if (set.targetHoldSeconds != null) '${set.targetHoldSeconds}s hold',
      if (set.targetWeightKg != null)
        set.targetWeightKg! > 0
            ? (perDumbbell
                ? '${_fmtKg(set.targetWeightKg!)} kg per hand'
                : isWeightedCalisthenics
                ? '+${_fmtKg(set.targetWeightKg!)} kg added'
                : '${_fmtKg(set.targetWeightKg!)} kg')
            : (usesExternalLoad(exercise) ? 'working weight (kg)' : '0 kg'),
      if (set.targetAssistanceKg != null)
        set.targetAssistanceKg! > 0
            ? '≤ ${_fmtKg(set.targetAssistanceKg!)} kg assistance'
            : '0 kg assistance (unassisted)',
    ];
    return parts.isEmpty ? 'Open target' : parts.join(' • ');
  }

  /// Builds explicit metric breakdown distinguishing missing (`null`) values
  /// from recorded zero (`0`) values.
  List<String> _actualMetricParts() {
    final perDumbbell = usesDumbbells(exercise);
    final needHold = requiresHoldInput(exercise, set);
    final needReps = requiresRepsInput(exercise, set);
    final needWeight = requiresWeightInput(exercise, set);
    final needAssist = requiresAssistanceInput(exercise, set);
    final isWeightedCalisthenics =
        !usesExternalLoad(exercise) &&
        !needAssist &&
        ((set.targetWeightKg != null && set.targetWeightKg! > 0) ||
            (set.weightKg != null && set.weightKg! > 0));

    final hasAnyRecorded =
        set.reps != null ||
        set.weightKg != null ||
        set.assistanceKg != null ||
        set.holdSeconds != null;
    if (!hasAnyRecorded) {
      return const ['Not performed (missing performance)'];
    }

    final parts = <String>[];

    // 1. Repetitions
    if (needReps || set.reps != null) {
      if (set.reps == null) {
        parts.add('Reps: missing');
      } else if (set.reps == 0) {
        parts.add('0 reps (recorded 0)');
      } else {
        parts.add('${set.reps} reps');
      }
    }

    // 2. Hold duration
    if (needHold || set.holdSeconds != null) {
      if (set.holdSeconds == null) {
        parts.add('Hold: missing');
      } else if (set.holdSeconds == 0) {
        parts.add('0s hold (recorded 0)');
      } else {
        parts.add('${set.holdSeconds}s hold');
      }
    }

    // 3. Actual weight / Dumbbell weight per hand / Added resistance
    if (needWeight || (set.weightKg != null && !needAssist)) {
      if (set.weightKg == null) {
        parts.add(perDumbbell ? 'Weight/hand: missing' : 'Weight: missing');
      } else if (set.weightKg == 0) {
        parts.add(
          perDumbbell
              ? '0 kg per hand (recorded 0)'
              : '0 kg (recorded 0)',
        );
      } else {
        final formatted = _fmtKg(set.weightKg!);
        if (perDumbbell) {
          parts.add('$formatted kg per hand');
        } else if (isWeightedCalisthenics) {
          parts.add('+$formatted kg added');
        } else {
          parts.add('$formatted kg');
        }
      }
    }

    // 4. Assistance
    if (needAssist || set.assistanceKg != null) {
      if (set.assistanceKg == null) {
        parts.add('Assistance: missing');
      } else if (set.assistanceKg == 0) {
        parts.add('0 kg assistance (recorded 0 / unassisted)');
      } else {
        parts.add('${_fmtKg(set.assistanceKg!)} kg assistance');
      }
    }

    return parts.isEmpty
        ? const ['Not performed (missing performance)']
        : parts;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final evalStatus = evaluateHistoricalSet(exercise, set);

    final (statusLabel, statusColor, statusIcon) = switch (evalStatus) {
      SetEvaluationStatus.passed => (
        'PASSED',
        colors.primary,
        Icons.check_circle_rounded,
      ),
      SetEvaluationStatus.failed => (
        'FAILED',
        Colors.redAccent,
        Icons.cancel_rounded,
      ),
      SetEvaluationStatus.pending => (
        'PENDING',
        const Color(0xFF8B949E),
        Icons.radio_button_unchecked_rounded,
      ),
    };

    final targetText = _prescribedTargetSummary();
    final actualText = _actualMetricParts().join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ForgeTheme.recessedColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isUnilateralExercise(exercise) && totalSets.isEven)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                formatSetLabel(exercise, index, totalSets: totalSets),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            )
          else
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Target: ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        targetText,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Actual: ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        actualText,
                        style: TextStyle(
                          color: evalStatus == SetEvaluationStatus.pending
                              ? colors.onSurfaceVariant
                              : colors.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 12, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
