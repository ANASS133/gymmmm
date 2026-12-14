import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/widgets/empty_state.dart';
import '../../program/presentation/program_actions.dart';
import '../data/exercise_swap_catalog.dart';
import '../data/workout_providers.dart';
import '../data/workout_repository.dart';
import 'quick_swap_sheet.dart';
import 'workout_save_queue.dart';
import 'workout_set_row.dart';

enum WorkoutSessionOutcome { completed, discarded }

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key, required this.sessionId});
  final int sessionId;
  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  final _saves = WorkoutSaveQueue();
  bool _closing = false;
  @override
  void initState() {
    super.initState();
    _saves.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _saves.removeListener(_refresh);
    _saves.dispose();
    super.dispose();
  }

  WorkoutRepository get _repo => ref.read(workoutRepositoryProvider);

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _leave() async {
    if (_closing) return;
    setState(() => _closing = true);
    try {
      await _saves.settled;
      if (!mounted) return;
      if (_saves.isClean) {
        Navigator.pop(context);
      } else {
        _message(
          'Correct invalid values or retry unsaved changes before leaving. You can also discard this workout.',
        );
      }
    } finally {
      if (mounted) setState(() => _closing = false);
    }
  }

  Future<void> _close({required bool discard}) async {
    if (_closing) return;
    setState(() => _closing = true);
    try {
      await _saves.settled;
      if (!mounted) return;
      if (!discard && !_saves.isClean) {
        _message(
          'Correct invalid values and retry unsaved changes before finishing.',
        );
        return;
      }
      final latest = await _repo.load(widget.sessionId);
      if (!mounted || latest == null) return;
      if (!latest.isActive) {
        Navigator.pop(context, WorkoutSessionOutcome.completed);
        return;
      }
      if (!discard && latest.completedCount == 0) {
        _message('Complete at least one set before finishing.');
        return;
      }
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(discard ? 'Discard this workout?' : 'Finish workout?'),
          content: Text(
            discard
                ? 'This removes this unfinished session and its logged sets. Your program and completed history are preserved.'
                : '${latest.completedCount} completed sets will count toward progress. ${latest.sets.length - latest.completedCount} incomplete sets will remain excluded.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep training'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(discard ? 'Discard workout' : 'Finish workout'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
      if (discard) {
        await _repo.discard(widget.sessionId);
      } else {
        await _repo.finish(widget.sessionId);
      }
      if (mounted) {
        Navigator.pop(
          context,
          discard
              ? WorkoutSessionOutcome.discarded
              : WorkoutSessionOutcome.completed,
        );
      }
    } catch (error) {
      if (mounted) _message(errorMessage(error));
    } finally {
      if (mounted) setState(() => _closing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(workoutSessionProvider(widget.sessionId));
    return PopScope(
      canPop: _saves.isClean && !_closing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            data.asData?.value?.isActive == false
                ? 'Workout saved'
                : 'Workout in progress',
          ),
          actions: [
            TextButton(
              onPressed: _closing || data.asData?.value?.isActive != true
                  ? null
                  : () => _close(discard: true),
              child: const Text('Discard'),
            ),
          ],
        ),
        body: SafeArea(
          child: data.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Workout unavailable',
              message: 'Your saved data is still on this device. Try loading it again.',
              action: FilledButton(
                onPressed: () =>
                    ref.invalidate(workoutSessionProvider(widget.sessionId)),
                child: const Text('Retry'),
              ),
            ),
            data: (workout) {
              if (workout == null) {
                return const EmptyState(
                  icon: Icons.fitness_center,
                  title: 'Workout no longer exists',
                  message: 'Return to Home to start another workout.',
                );
              }
              if (!workout.isActive) {
                return EmptyState(
                  icon: Icons.check_circle_outline,
                  title: 'Workout saved',
                  message:
                      '${workout.completedCount} completed sets saved to your training history.',
                  action: FilledButton(
                    onPressed: () =>
                        Navigator.pop(context, WorkoutSessionOutcome.completed),
                    child: const Text('Back to Home'),
                  ),
                );
              }
              final repo = _repo;
              final isMastery = workout.isMastery;
              final levelNum = workout.masteryLevelNumber;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            isMastery
                                ? 'MASTERY CHALLENGE / PRESCRIBED SESSION'
                                : 'TRAIN / LOG / REPEAT',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              letterSpacing: 2,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (isMastery)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.primary
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                levelNum != null
                                    ? 'Level $levelNum / 80'
                                    : 'Mastery Level / 80',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        workout.session.name,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${workout.completedCount} / ${workout.sets.length} sets completed',
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: workout.sets.isEmpty
                            ? 0
                            : workout.completedCount / workout.sets.length,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _saves.hasFailed
                              ? 'Changes not saved'
                              : _saves.invalid.isNotEmpty
                              ? 'Correct invalid values below'
                              : _saves.pending > 0
                              ? 'Saving on device...'
                              : 'Saved on device',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      if (_saves.hasFailed) ...[
                        const SizedBox(height: 8),
                        Text(
                          errorMessage(_saves.error!),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        TextButton(
                          onPressed: _closing || _saves.pending > 0
                              ? null
                              : _saves.retry,
                          child: const Text('Retry saving changes'),
                        ),
                      ],
                      const SizedBox(height: 24),
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        itemCount: workout.exercises.length,
                        onReorderItem: (from, to) {
                          if (!_closing && !isMastery) {
                            _saves.run(
                              () => repo.reorderExercises(
                                widget.sessionId,
                                moveItem(
                                  workout.exercises.map((e) => e.id).toList(),
                                  from,
                                  to,
                                ),
                              ),
                            );
                          }
                        },
                        itemBuilder: (context, index) {
                          final exercise = workout.exercises[index];
                          final sets = workout.setsFor(exercise.id);
                          final previous = workout
                              .previous[ExerciseIdentity.historyKey(exercise)];
                          final dumbbells = ExerciseIdentity.perHand(exercise);
                          return Padding(
                            key: ValueKey(exercise.id),
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        final swapInfo =
                                            ExerciseSwapInfo.tryParse(
                                              exercise.notes,
                                            );
                                        final theme = Theme.of(context);
                                        final colors = theme.colorScheme;
                                        final hasLoggedSets = sets.any(
                                          (s) =>
                                              s.isCompleted ||
                                              s.reps != null ||
                                              s.weightKg != null ||
                                              s.assistanceKg != null ||
                                              s.holdSeconds != null,
                                        );

                                        Future<void> triggerSwap() async {
                                          if (hasLoggedSets) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Sets already logged for ${exercise.name}. Clear logged inputs before swapping to protect your training history.',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          final result =
                                              await showQuickSwapSheet(
                                                context: context,
                                                exercise: exercise,
                                                prescribedSetsCount:
                                                    sets.length,
                                                originalTargetReps: sets
                                                    .firstOrNull
                                                    ?.targetReps,
                                              );
                                          if (result != null) {
                                            await _saves.run(
                                              () => repo.swapExercise(
                                                sessionId: widget.sessionId,
                                                sessionExerciseId: exercise.id,
                                                alternative: result.alternative,
                                                rememberPreference:
                                                    result.remember,
                                              ),
                                            );
                                          }
                                        }

                                        if (swapInfo != null) {
                                          return Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (!isMastery)
                                                ReorderableDragStartListener(
                                                  index: index,
                                                  enabled: !_closing,
                                                  child: const Padding(
                                                    padding: EdgeInsets.only(
                                                      right: 12,
                                                      top: 4,
                                                    ),
                                                    child: Icon(
                                                      Icons.drag_indicator,
                                                    ),
                                                  ),
                                                ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${swapInfo.originalName} → ${exercise.name}',
                                                      style: theme
                                                          .textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w800,
                                                          ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 7,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: colors.primary
                                                            .withValues(
                                                              alpha: 0.15,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                        border: Border.all(
                                                          color: colors.primary
                                                              .withValues(
                                                                alpha: 0.35,
                                                              ),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        swapInfo.isApproved
                                                            ? 'Substituted (Approved)'
                                                            : 'Substituted (Custom)',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: colors.primary,
                                                          letterSpacing: 0.5,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              IconButton(
                                                tooltip:
                                                    'Revert to ${swapInfo.originalName}',
                                                icon: const Icon(
                                                  Icons.undo,
                                                  size: 20,
                                                ),
                                                onPressed: _closing
                                                    ? null
                                                    : () async {
                                                        if (hasLoggedSets) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Sets already logged for ${exercise.name}. Clear logged inputs before reverting to ${swapInfo.originalName}.',
                                                              ),
                                                            ),
                                                          );
                                                          return;
                                                        }
                                                        await _saves.run(
                                                          () => repo
                                                              .undoSwapExercise(
                                                                sessionId: widget
                                                                    .sessionId,
                                                                sessionExerciseId:
                                                                    exercise.id,
                                                              ),
                                                        );
                                                      },
                                              ),
                                              IconButton(
                                                tooltip: 'Swap again',
                                                icon: const Icon(
                                                  Icons.swap_horiz,
                                                  size: 22,
                                                ),
                                                onPressed: _closing
                                                    ? null
                                                    : triggerSwap,
                                              ),
                                            ],
                                          );
                                        }

                                        return Row(
                                          children: [
                                            if (!isMastery)
                                              ReorderableDragStartListener(
                                                index: index,
                                                enabled: !_closing,
                                                child: const Padding(
                                                  padding: EdgeInsets.only(
                                                    right: 12,
                                                  ),
                                                  child: Icon(
                                                    Icons.drag_indicator,
                                                  ),
                                                ),
                                              ),
                                            Expanded(
                                              child: Text(
                                                exercise.name,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Swap exercise',
                                              icon: const Icon(
                                                Icons.swap_horiz,
                                                size: 22,
                                              ),
                                              onPressed: _closing
                                                  ? null
                                                  : triggerSwap,
                                            ),
                                            if (!isMastery)
                                              IconButton(
                                                tooltip: 'Remove exercise',
                                                onPressed: _closing
                                                    ? null
                                                    : () async {
                                                        if (await confirmDelete(
                                                          context,
                                                          'Remove ${exercise.name}?',
                                                          'This removes its logged sets from this session. Your template is preserved.',
                                                        )) {
                                                          final removed =
                                                              await _saves.run(
                                                                () => repo
                                                                    .removeExercise(
                                                                      widget
                                                                          .sessionId,
                                                                      exercise
                                                                          .id,
                                                                    ),
                                                              );
                                                          if (removed) {
                                                            _saves.forgetSets(
                                                              sets.map(
                                                                (s) => s.id,
                                                              ),
                                                            );
                                                          }
                                                        }
                                                      },
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  size: 20,
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${exercise.equipment} / ${exercise.category}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    if (dumbbells)
                                      const Padding(
                                        padding: EdgeInsets.only(top: 8),
                                        child: Text(
                                          'Enter the weight of ONE dumbbell, in kilograms.',
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Last Performance',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge,
                                        ),
                                        const SizedBox(height: 6),
                                        if (previous == null)
                                          const Text(
                                            'No previous completed performance.',
                                          )
                                        else ...[
                                          Text(
                                            'Last session: ${previous.completedAt.day}/${previous.completedAt.month}/${previous.completedAt.year} · ${previous.name}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                          const SizedBox(height: 6),
                                          for (
                                            var i = 0;
                                            i < previous.sets.length;
                                            i++
                                          )
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 4,
                                              ),
                                              child: Text(
                                                'Set ${i + 1}: ${actualSetLabel(previous.sets[i], perDumbbell: previous.perHand)}',
                                              ),
                                            ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    ReorderableListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      buildDefaultDragHandles: false,
                                      itemCount: sets.length,
                                      onReorderItem: (from, to) {
                                        if (!_closing && !isMastery) {
                                          _saves.run(
                                            () => repo.reorderSets(
                                              widget.sessionId,
                                              exercise.id,
                                              moveItem(
                                                sets.map((s) => s.id).toList(),
                                                from,
                                                to,
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      itemBuilder: (context, setIndex) {
                                        final set = sets[setIndex];
                                        return WorkoutSetRow(
                                          key: ValueKey(set.id),
                                          set: set,
                                          exercise: exercise,
                                          index: setIndex,
                                          enabled: !_closing,
                                          isStructureLocked: isMastery,
                                          canComplete:
                                              _saves.pending == 0 &&
                                              !_saves.hasFailed &&
                                              !_saves.invalid.keys.any(
                                                (k) =>
                                                    k.startsWith('${set.id}/'),
                                              ),
                                          onChange: (field, value, error) {
                                            _saves.validate(
                                              '${set.id}/${field.name}',
                                              error,
                                            );
                                            if (error == null) {
                                              _saves.run(
                                                () => repo.updateField(
                                                  widget.sessionId,
                                                  set.id,
                                                  field,
                                                  value,
                                                ),
                                              );
                                            }
                                          },
                                          onComplete: () {
                                            FocusScope.of(context).unfocus();
                                            _saves.run(
                                              () => repo.setCompleted(
                                                widget.sessionId,
                                                set.id,
                                                !set.isCompleted,
                                              ),
                                            );
                                          },
                                          onDelete: () async {
                                            if (isMastery) return;
                                            if (await confirmDelete(
                                              context,
                                              'Delete set ${setIndex + 1}?',
                                              'Remove this set and its logged values from the current workout?',
                                            )) {
                                              final removed = await _saves.run(
                                                () => repo.deleteSet(
                                                  widget.sessionId,
                                                  set.id,
                                                ),
                                              );
                                              if (removed) {
                                                _saves.forgetSets([set.id]);
                                              }
                                            }
                                          },
                                        );
                                      },
                                    ),
                                    if (!isMastery)
                                      TextButton.icon(
                                        onPressed: _closing
                                            ? null
                                            : () => _saves.run(() async {
                                                await repo.addSet(
                                                  widget.sessionId,
                                                  exercise.id,
                                                );
                                              }),
                                        icon: const Icon(Icons.add),
                                        label: const Text('Add set'),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      if (!isMastery) ...[
                        OutlinedButton.icon(
                          onPressed: _closing
                              ? null
                              : () async {
                                  final db = ref.read(databaseProvider);
                                  final exercises = await db
                                      .select(db.exercises)
                                      .get();
                                  exercises.sort(
                                    (a, b) => a.name.compareTo(b.name),
                                  );
                                  if (!context.mounted) return;
                                  final id = await showDialog<int>(
                                    context: context,
                                    builder: (ctx) => SimpleDialog(
                                      title: const Text('Add exercise'),
                                      children: [
                                        for (final ex in exercises)
                                          SimpleDialogOption(
                                            onPressed: () =>
                                                Navigator.pop(ctx, ex.id),
                                            child: Text(
                                              '${ex.name} (${ex.equipment})',
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                  if (id != null && mounted) {
                                    _saves.run(() async {
                                      await repo.addExercise(
                                        widget.sessionId,
                                        id,
                                      );
                                    });
                                  }
                                },
                          icon: const Icon(Icons.add),
                          label: const Text('Add exercise'),
                        ),
                        const SizedBox(height: 20),
                      ],
                      FilledButton.icon(
                        onPressed: _closing
                            ? null
                            : () => _close(discard: false),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(
                          _closing ? 'Saving workout...' : 'Finish workout',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Enter your actual performance for each set. Sets save and evaluate automatically as Passed, Failed, or Pending.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
