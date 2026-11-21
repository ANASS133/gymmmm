import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'gym_weight_progression.dart';
import 'level_evaluator.dart';
import 'level_models.dart';

class LevelRepository {
  LevelRepository(this.db);
  final AppDatabase db;

  /// Idempotently initializes and syncs track definition with local Drift state.
  /// Preserves all existing user progress, completions, and unlock states.
  Future<void> syncTrack(TrackDefinition track) => db.transaction(() async {
    final now = DateTime.now();

    // 1. Check or update track metadata
    final existingMeta = await (db.select(
      db.trackMetadataRecords,
    )..where((m) => m.trackId.equals(track.trackId))).getSingleOrNull();

    if (existingMeta == null) {
      await db
          .into(db.trackMetadataRecords)
          .insert(
            TrackMetadataRecordsCompanion.insert(
              trackId: track.trackId,
              version: Value(track.version),
              contentHash: Value('v${track.version}'),
              lastImportedAt: now,
            ),
          );
    } else if (existingMeta.version != track.version) {
      await (db.update(
        db.trackMetadataRecords,
      )..where((m) => m.trackId.equals(track.trackId))).write(
        TrackMetadataRecordsCompanion(
          version: Value(track.version),
          contentHash: Value('v${track.version}'),
          lastImportedAt: Value(now),
        ),
      );
    }

    // 2. Ensure each level has a progress entry without resetting progress
    final existingProgress = await (db.select(
      db.levelProgressRecords,
    )..where((p) => p.trackId.equals(track.trackId))).get();

    final map = {for (final p in existingProgress) p.levelId: p};

    for (final lvl in track.levels) {
      final current = map[lvl.id];
      if (current == null) {
        // Level 1 is unlocked by default; all others start locked
        final unlockByDefault = lvl.number == 1;
        await db
            .into(db.levelProgressRecords)
            .insert(
              LevelProgressRecordsCompanion.insert(
                trackId: track.trackId,
                levelId: lvl.id,
                levelNumber: lvl.number,
                isUnlocked: Value(unlockByDefault),
                isPassed: const Value(false),
                unlockedAt: Value(unlockByDefault ? now : null),
                completionStatus: Value(
                  unlockByDefault
                      ? LevelCompletionStatus.available
                      : LevelCompletionStatus.locked,
                ),
              ),
            );
      }
    }
  });

  Stream<List<LevelProgressRecord>> watchTrackProgress(String trackId) =>
      (db.select(db.levelProgressRecords)
            ..where((p) => p.trackId.equals(trackId))
            ..orderBy([(p) => OrderingTerm.asc(p.levelNumber)]))
          .watch();

  Stream<List<LevelAttempt>> watchTrackAttempts(String trackId) =>
      (db.select(db.levelAttempts)
            ..where((a) => a.trackId.equals(trackId))
            ..orderBy([(a) => OrderingTerm.desc(a.startedAt)]))
          .watch();

  Future<LevelProgressRecord?> getProgress(String trackId, String levelId) =>
      (db.select(db.levelProgressRecords)..where(
            (p) => p.trackId.equals(trackId) & p.levelId.equals(levelId),
          ))
          .getSingleOrNull();

  Future<List<LevelAttempt>> getAttemptsForLevel(
    String trackId,
    int levelNumber,
  ) =>
      (db.select(db.levelAttempts)
            ..where(
              (a) =>
                  a.trackId.equals(trackId) & a.levelNumber.equals(levelNumber),
            )
            ..orderBy([(a) => OrderingTerm.desc(a.startedAt)]))
          .get();

  /// Starts an active workout attempt for an unlocked level.
  Future<int> startLevelSession({
    required TrackDefinition track,
    required LevelDefinition level,
  }) => db.transaction(() async {
    final progress = await getProgress(track.trackId, level.id);
    final isUnlocked = progress?.isUnlocked ?? (level.number == 1);
    if (!isUnlocked) {
      throw StateError(
        'Level ${level.number} is locked. Complete Level ${level.number - 1} first.',
      );
    }

    // Find existing active session
    final active =
        await (db.select(db.workoutSessions)
              ..where((s) => s.completedAt.isNull() & s.activeSlot.equals(1)))
            .getSingleOrNull();

    if (active != null) {
      final belongsToLevel =
          active.notes.contains('Level ID: ${level.id}') &&
          active.notes.contains('Track: ${track.trackId}');
      if (belongsToLevel) return active.id;
      throw StateError(
        'Finish or discard the active workout before starting a mastery level.',
      );
    }

    // Resolve baseline-driven gym weights and enforce required baselines
    // before creating the session (never invent starting weights).
    final baselineRows = await db.select(db.exerciseBaselines).get();
    final baselineMap = {for (final b in baselineRows) b.exerciseId: b};
    final resolvedLevel = GymWeightProgression.resolveLevel(level, baselineMap);
    if (!resolvedLevel.hasAllRequiredBaselines) {
      throw MissingBaselineException(resolvedLevel.missingBaselineExercises);
    }
    final concreteLevel = resolvedLevel.toConcreteLevel();

    final sessionName =
        '[${track.trackName}] Lvl ${level.number}: ${level.title}';
    final now = DateTime.now();

    final sessionId = await db
        .into(db.workoutSessions)
        .insert(
          WorkoutSessionsCompanion.insert(
            name: sessionName,
            startedAt: now,
            activeSlot: const Value(1),
            notes: Value('Level ID: ${level.id} | Track: ${track.trackId}'),
          ),
        );

    // Populate exercises and snapshotted target sets in kg
    for (int i = 0; i < concreteLevel.exercises.length; i++) {
      final exDef = concreteLevel.exercises[i];

      final sessionExId = await db
          .into(db.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              sessionId: sessionId,
              masteryExerciseId: Value(exDef.id),
              name: exDef.name,
              category: exDef.category,
              equipment: exDef.equipment,
              notes: Value(
                exDef.perSide
                    ? '[PER_SIDE] ${exDef.notes}'.trim()
                    : exDef.notes,
              ),
              position: i,
            ),
          );

      final effectiveSets = exDef.expandedSetTargets;

      for (int s = 0; s < effectiveSets.length; s++) {
        final target = effectiveSets[s];
        await db
            .into(db.sessionSets)
            .insert(
              SessionSetsCompanion.insert(
                sessionExerciseId: sessionExId,
                position: s,
                isCompleted: const Value(false),
                targetReps: Value(target.targetReps),
                targetWeightKg: Value(
                  target.targetWeightKg ?? (target.requiresWeight ? 0 : null),
                ),
                targetAssistanceKg: Value(
                  target.targetAssistanceKg ??
                      (target.requiresAssistance ? 0 : null),
                ),
                targetHoldSeconds: Value(target.targetHoldSeconds),
              ),
            );
      }
    }

    return sessionId;
  });

  /// Extracts the `(trackId, levelId)` context stored on a mastery [WorkoutSession].
  static ({String trackId, String levelId})? extractMasteryContext(
    WorkoutSession session,
  ) {
    final levelMatch = RegExp(r'Level ID:\s*([^\s|]+)').firstMatch(
      session.notes,
    );
    final trackMatch = RegExp(r'Track:\s*([^\s|]+)').firstMatch(
      session.notes,
    );
    if (levelMatch == null || trackMatch == null) return null;
    final levelId = levelMatch.group(1)!.trim();
    final trackId = trackMatch.group(1)!.trim();
    if (levelId.isEmpty || trackId.isEmpty) return null;
    return (trackId: trackId, levelId: levelId);
  }

  /// Evaluates an explicitly finished session against the current level and
  /// subsequent consecutive levels in the same track, updating unlock and
  /// auto-skip states atomically and idempotently inside a single transaction.
  Future<LevelEvaluationResult> finalizeLevelAttempt({
    required TrackDefinition track,
    required LevelDefinition level,
    required int sessionId,
    required bool isAbandoned,
  }) => db.transaction(() async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(sessionId))).getSingleOrNull();

    // Discarding an unfinished workout removes the session and must not record
    // a new LevelAttempt, increment attemptsCount, or alter level unlocks.
    if (isAbandoned || session == null) {
      return const LevelEvaluationResult(
        isPassed: false,
        failureReason: 'Workout was discarded before completion.',
        exerciseResults: [],
      );
    }

    // Idempotency guard: if this session was already finalized for this level,
    // return the persisted outcome without mutating state or creating duplicates.
    final existingAttempt =
        await (db.select(db.levelAttempts)..where(
              (attempt) =>
                  attempt.sessionId.equals(sessionId) &
                  attempt.trackId.equals(track.trackId) &
                  attempt.levelId.equals(level.id),
            ))
            .getSingleOrNull();
    if (existingAttempt != null) {
      final skippedRows =
          await (db.select(db.levelProgressRecords)
                ..where(
                  (p) =>
                      p.trackId.equals(track.trackId) &
                      p.autoSkippedByAttemptId.equals(existingAttempt.id),
                )
                ..orderBy([(p) => OrderingTerm.asc(p.levelNumber)]))
              .get();
      final skippedNumbers = skippedRows.map((p) => p.levelNumber).toList();
      final highestPassed = skippedNumbers.isNotEmpty
          ? skippedNumbers.last
          : level.number;
      final nextLevel = existingAttempt.isPassed
          ? track.getLevelByNumber(highestPassed + 1)
          : null;
      return LevelEvaluationResult(
        isPassed: existingAttempt.isPassed,
        failureReason: existingAttempt.isPassed
            ? null
            : existingAttempt.evaluationNotes,
        exerciseResults: const [],
        completedLevelNumber: existingAttempt.isPassed ? level.number : null,
        autoSkippedLevelNumbers: skippedNumbers,
        nextUnlockedLevelNumber: nextLevel?.number,
        trackCompleted: existingAttempt.isPassed && nextLevel == null,
        attemptId: existingAttempt.id,
        sessionId: existingAttempt.sessionId,
      );
    }

    final exercises = await (db.select(
      db.sessionExercises,
    )..where((e) => e.sessionId.equals(sessionId))).get();

    final sets = exercises.isEmpty
        ? const <SessionSet>[]
        : await (db.select(db.sessionSets)..where(
              (s) => s.sessionExerciseId.isIn(exercises.map((e) => e.id)),
            ))
            .get();

    final isFinished = session?.completedAt != null && !isAbandoned;

    final baselineRows = await db.select(db.exerciseBaselines).get();
    final baselineMap = {for (final b in baselineRows) b.exerciseId: b};

    // Preserve target weights snapshotted on this session's sets so later
    // baseline edits never alter an active or historical workout's targets.
    final effectiveCurrentLevel = _applySessionTargetSnapshots(
      level: level,
      exercises: exercises,
      sets: sets,
      baselines: baselineMap,
    );

    final smartSkip = LevelEvaluator.evaluateSmartSkip(
      track: track,
      currentLevel: effectiveCurrentLevel,
      exercises: exercises,
      sets: sets,
      isFinished: isFinished,
      isAbandoned: isAbandoned,
      baselines: baselineMap.isNotEmpty ? baselineMap : null,
    );
    final currentEval = smartSkip.currentLevelResult;

    final now = DateTime.now();

    // 1. Insert the single real attempt record for the current level.
    final attemptId = await db
        .into(db.levelAttempts)
        .insert(
          LevelAttemptsCompanion.insert(
            trackId: track.trackId,
            levelId: level.id,
            levelNumber: level.number,
            levelVersion: Value(track.version),
            sessionId: Value(session?.id),
            startedAt: session?.startedAt ?? now,
            completedAt: Value(now),
            isPassed: Value(currentEval.isPassed),
            isAbandoned: Value(isAbandoned),
            evaluationNotes: Value(
              currentEval.failureReason ?? 'Passed all criteria',
            ),
          ),
        );

    // 2. Update current level progress without losing prior achievements.
    final progress = await getProgress(track.trackId, level.id);
    final currentAttempts = (progress?.attemptsCount ?? 0) + 1;
    final wasPassedBefore = progress?.isPassed ?? false;
    final nowPassed = wasPassedBefore || currentEval.isPassed;

    final currentStatus = currentEval.isPassed
        ? LevelCompletionStatus.completed
        : (progress?.completionStatus ??
              (wasPassedBefore
                  ? LevelCompletionStatus.completed
                  : LevelCompletionStatus.available));

    await (db.update(db.levelProgressRecords)..where(
          (p) => p.trackId.equals(track.trackId) & p.levelId.equals(level.id),
        ))
        .write(
          LevelProgressRecordsCompanion(
            isUnlocked: const Value(true),
            isPassed: Value(nowPassed),
            unlockedAt: Value(progress?.unlockedAt ?? now),
            passedAt: Value(nowPassed ? (progress?.passedAt ?? now) : null),
            attemptsCount: Value(currentAttempts),
            bestAttemptId: Value(
              currentEval.isPassed ? attemptId : progress?.bestAttemptId,
            ),
            completionStatus: Value(currentStatus),
            autoSkippedByAttemptId: currentEval.isPassed
                ? const Value(null)
                : const Value.absent(),
            autoSkippedBySessionId: currentEval.isPassed
                ? const Value(null)
                : const Value.absent(),
            autoSkipReason: currentEval.isPassed
                ? const Value(null)
                : const Value.absent(),
          ),
        );

    // 3. If current level failed, do not skip or unlock anything.
    if (!currentEval.isPassed) {
      return LevelEvaluationResult(
        isPassed: false,
        failureReason: currentEval.failureReason,
        exerciseResults: currentEval.exerciseResults,
        attemptId: attemptId,
        sessionId: session?.id,
      );
    }

    // 4. Mark qualifying consecutive subsequent levels as `auto_skipped`,
    //    preserving any level that was already passed earlier.
    final newlyAutoSkippedNumbers = <int>[];
    final sessionLabel = session?.name ?? 'Level ${level.number} workout';

    for (final skippedLevel in smartSkip.autoSkippedLevels) {
      final skippedProgress = await getProgress(track.trackId, skippedLevel.id);
      if (skippedProgress == null) continue;
      if (skippedProgress.isPassed) {
        // Preserve already completed or previously auto-skipped progress.
        continue;
      }

      await (db.update(db.levelProgressRecords)..where(
            (p) =>
                p.trackId.equals(track.trackId) &
                p.levelId.equals(skippedLevel.id),
          ))
          .write(
            LevelProgressRecordsCompanion(
              isUnlocked: const Value(true),
              isPassed: const Value(true),
              unlockedAt: Value(skippedProgress.unlockedAt ?? now),
              passedAt: Value(now),
              completionStatus: const Value(LevelCompletionStatus.autoSkipped),
              autoSkippedByAttemptId: Value(attemptId),
              autoSkippedBySessionId: Value(session?.id),
              autoSkipReason: Value(
                'Auto-completed by Level ${level.number} workout ($sessionLabel): '
                'every required exercise and set met Level ${skippedLevel.number} targets.',
              ),
            ),
          );
      newlyAutoSkippedNumbers.add(skippedLevel.number);
    }

    // 5. Unlock ONLY the first consecutive unpassed level (if any).
    final nextLevel = smartSkip.nextUnlockedLevel;
    if (nextLevel != null) {
      final nextProgress = await getProgress(track.trackId, nextLevel.id);
      if (nextProgress != null && !nextProgress.isUnlocked) {
        await (db.update(db.levelProgressRecords)..where(
              (p) =>
                  p.trackId.equals(track.trackId) &
                  p.levelId.equals(nextLevel.id),
            ))
            .write(
              LevelProgressRecordsCompanion(
                isUnlocked: const Value(true),
                unlockedAt: Value(now),
                completionStatus: Value(
                  nextProgress.isPassed
                      ? nextProgress.completionStatus
                      : LevelCompletionStatus.available,
                ),
              ),
            );
      }
    }

    return LevelEvaluationResult(
      isPassed: true,
      failureReason: null,
      exerciseResults: currentEval.exerciseResults,
      completedLevelNumber: level.number,
      autoSkippedLevelNumbers: newlyAutoSkippedNumbers,
      nextUnlockedLevelNumber: nextLevel?.number,
      trackCompleted: currentEval.trackCompleted,
      attemptId: attemptId,
      sessionId: session?.id,
    );
  });

  /// Builds the effective [LevelDefinition] for the attempted session using
  /// the concrete target kg snapshotted on [sets] when the session started.
  LevelDefinition _applySessionTargetSnapshots({
    required LevelDefinition level,
    required List<SessionExercise> exercises,
    required List<SessionSet> sets,
    required Map<String, ExerciseBaseline> baselines,
  }) {
    final resolvedExercises = <ExerciseTargetDefinition>[];
    for (final ex in level.exercises) {
      final matchingEx = exercises
          .where((e) => e.masteryExerciseId == ex.id)
          .firstOrNull;
      double? snapWeight;
      double? snapAssist;
      if (matchingEx != null) {
        final exSets = sets
            .where((s) => s.sessionExerciseId == matchingEx.id)
            .toList();
        for (final s in exSets) {
          if (s.targetWeightKg != null && s.targetWeightKg! > 0) {
            snapWeight = s.targetWeightKg;
            break;
          }
        }
        if (ex.requiresAssistance) {
          for (final s in exSets) {
            if (s.targetAssistanceKg != null && s.targetAssistanceKg! >= 0) {
              snapAssist = s.targetAssistanceKg;
              break;
            }
          }
        }
      }

      if (snapWeight != null || snapAssist != null) {
        resolvedExercises.add(
          ExerciseTargetDefinition(
            id: ex.id,
            name: ex.name,
            sets: ex.sets,
            targetReps: ex.targetReps,
            targetHoldSeconds: ex.targetHoldSeconds,
            targetWeightKg: snapWeight ?? ex.targetWeightKg,
            targetAssistanceKg: snapAssist ?? ex.targetAssistanceKg,
            perSide: ex.perSide,
            category: ex.category,
            equipment: ex.equipment,
            notes: ex.notes,
            loadDescription: ex.loadDescription,
            assistanceDescription: ex.assistanceDescription,
            baselineLoadPercent: ex.baselineLoadPercent,
            loadPerHand: ex.loadPerHand,
            assistanceReductionKg: ex.assistanceReductionKg,
            assistanceVariation: ex.assistanceVariation,
            setTargets: ex.setTargets,
          ),
        );
      } else {
        final resolved = GymWeightProgression.resolveExercise(
          ex,
          baseline: baselines[ex.id],
        );
        resolvedExercises.add(resolved.toConcreteDefinition());
      }
    }

    return LevelDefinition(
      id: level.id,
      number: level.number,
      sectionId: level.sectionId,
      title: level.title,
      description: level.description,
      exercises: resolvedExercises,
    );
  }
}
