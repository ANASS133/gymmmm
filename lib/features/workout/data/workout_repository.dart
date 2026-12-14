import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';
import '../../../core/exercises/performance_validity.dart';
import 'exercise_swap_catalog.dart';
import 'workout_exercise_rules.dart';
import '../../challenges/data/challenge_repository.dart';

enum SetField { reps, weightKg, assistanceKg, holdSeconds }

class PreviousPerformance {
  const PreviousPerformance({
    required this.name,
    required this.equipment,
    required this.completedAt,
    required this.sets,
    this.perHand = false,
  });
  final String name;
  final String equipment;
  final DateTime completedAt;
  final List<SessionSet> sets;
  final bool perHand;
}

class WorkoutSnapshot {
  const WorkoutSnapshot({
    required this.session,
    required this.exercises,
    required this.sets,
    required this.previous,
  });
  final WorkoutSession session;
  final List<SessionExercise> exercises;
  final List<SessionSet> sets;
  final Map<Object, PreviousPerformance> previous;
  bool get isActive => session.completedAt == null;
  int get completedCount => sets.where((s) => s.isCompleted).length;
  bool get isMastery => isMasterySession(session, exercises);
  int? get masteryLevelNumber => masteryLevelNumberForSession(session);
  List<SessionSet> setsFor(int entryId) =>
      sets.where((s) => s.sessionExerciseId == entryId).toList()
        ..sort((a, b) => a.position.compareTo(b.position));
}

bool isMasterySession(
  WorkoutSession session, [
  List<SessionExercise> exercises = const [],
]) {
  if (session.notes.contains('Level ID:') && session.notes.contains('Track:')) {
    return true;
  }
  return exercises.any(
    (e) =>
        e.historyKey == null &&
        e.exerciseId == null &&
        e.masteryExerciseId != null &&
        e.masteryExerciseId!.trim().isNotEmpty,
  );
}

int? masteryLevelNumberForSession(WorkoutSession session) {
  final nameMatch = RegExp(r'Lvl\s+(\d+)\b').firstMatch(session.name);
  if (nameMatch != null) {
    return int.tryParse(nameMatch.group(1)!);
  }
  final notesMatch = RegExp(r'Level ID:\s*\S+?_L?0*(\d+)\b')
      .firstMatch(session.notes);
  if (notesMatch != null) {
    return int.tryParse(notesMatch.group(1)!);
  }
  return null;
}

class WorkoutRepository {
  WorkoutRepository(this.db);
  final AppDatabase db;

  SimpleSelectStatement<$WorkoutSessionsTable, WorkoutSession> _activeQuery() =>
      db.select(db.workoutSessions)
        ..where((s) => s.completedAt.isNull())
        ..orderBy([
          (s) => OrderingTerm.desc(s.activeSlot),
          (s) => OrderingTerm.desc(s.startedAt),
          (s) => OrderingTerm.desc(s.id),
        ])
        ..limit(1);

  Stream<WorkoutSession?> watchActive() => _activeQuery().watchSingleOrNull();
  Future<WorkoutSession?> findActive() => _activeQuery().getSingleOrNull();

  Future<int> start(int templateId) => db.transaction(() async {
    final active = await findActive();
    if (active != null) return active.id;
    final template = await (db.select(
      db.workoutTemplates,
    )..where((t) => t.id.equals(templateId))).getSingleOrNull();
    if (template == null) throw StateError('This template no longer exists.');
    final entries =
        await (db.select(db.templateExercises)
              ..where((e) => e.templateId.equals(templateId))
              ..orderBy([
                (e) => OrderingTerm.asc(e.position),
                (e) => OrderingTerm.asc(e.id),
              ]))
            .get();
    if (entries.isEmpty) {
      throw StateError('Add an exercise to this template before starting.');
    }
    final sessionId = await db
        .into(db.workoutSessions)
        .insert(
          WorkoutSessionsCompanion.insert(
            name: template.name,
            startedAt: DateTime.now(),
            notes: Value(template.notes),
            activeSlot: const Value(1),
          ),
        );
    for (final entry in entries) {
      final exercise = await (db.select(
        db.exercises,
      )..where((e) => e.id.equals(entry.exerciseId))).getSingle();
      final id = await _insertExercise(sessionId, exercise, entry.position);
      final sets =
          await (db.select(db.templateSets)
                ..where((s) => s.templateExerciseId.equals(entry.id))
                ..orderBy([
                  (s) => OrderingTerm.asc(s.position),
                  (s) => OrderingTerm.asc(s.id),
                ]))
              .get();
      for (final set in sets) {
        await db
            .into(db.sessionSets)
            .insert(
              SessionSetsCompanion.insert(
                sessionExerciseId: id,
                position: set.position,
                targetReps: Value(set.reps),
                targetRepsMax: Value(set.repsMax),
                targetWeightKg: Value(set.weightKg),
                targetAssistanceKg: Value(set.assistanceKg),
                targetHoldSeconds: Value(set.holdSeconds),
              ),
            );
      }
    }
    return sessionId;
  });

  Stream<WorkoutSnapshot?> watchSession(int id) => db
      .customSelect(
        'SELECT 1',
        readsFrom: {db.workoutSessions, db.sessionExercises, db.sessionSets},
      )
      .watch()
      .asyncMap((_) => load(id));

  Future<WorkoutSnapshot?> load(int id) => db.transaction(() async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (session == null) return null;
    final rawExercises =
        await (db.select(db.sessionExercises)
              ..where((e) => e.sessionId.equals(id))
              ..orderBy([
                (e) => OrderingTerm.asc(e.position),
                (e) => OrderingTerm.asc(e.id),
              ]))
            .get();
    final exercises = [
      for (final ex in rawExercises)
        if (isBodyweightAssistedExercise(ex) &&
            ex.equipment == 'Assisted machine')
          ex.copyWith(equipment: 'Pull-up bar', category: 'Calisthenics')
        else
          ex,
    ];
    final bwAssistedExIds = {
      for (final ex in exercises)
        if (isBodyweightAssistedExercise(ex)) ex.id,
    };
    final ids = exercises.map((e) => e.id).toList();
    final rawSets = ids.isEmpty
        ? <SessionSet>[]
        : await (db.select(
            db.sessionSets,
          )..where((s) => s.sessionExerciseId.isIn(ids))).get();
    final sets = [
      for (final s in rawSets)
        if (bwAssistedExIds.contains(s.sessionExerciseId) &&
            (s.targetAssistanceKg != null || s.assistanceKg != null))
          s.copyWith(
            targetAssistanceKg: const Value(null),
            assistanceKg: const Value(null),
            isCompleted: (s.reps ?? 0) > 0,
          )
        else
          s,
    ];
    final previous = <Object, PreviousPerformance>{};
    for (final exercise in exercises) {
      final key = ExerciseIdentity.historyKey(exercise);
      if (!previous.containsKey(key)) {
        final performance = await previousFor(
          exercise,
          before: session.startedAt,
          excluding: id,
        );
        if (performance != null) previous[key] = performance;
      }
      // Compatibility for callers still reading numeric library keys.
      final numeric = exercise.historyKey ?? exercise.exerciseId;
      if (numeric != null &&
          previous[key] != null &&
          ExerciseSwapInfo.tryParse(exercise.notes) == null)
        previous[numeric] = previous[key]!;
    }
    return WorkoutSnapshot(
      session: session,
      exercises: exercises,
      sets: sets,
      previous: previous,
    );
  });

  static final _previousCaches =
      Expando<Map<String, Future<PreviousPerformance?>>>();

  static void invalidatePrevious(AppDatabase db) =>
      _previousCaches[db]?.clear();

  // Compatibility accepts a legacy library ID, while new callers pass the
  // actual session snapshot (including replacement identity and load units).
  Future<PreviousPerformance?> previousFor(
    Object identity, {
    required DateTime before,
    int? excluding,
  }) async {
    SessionExercise exercise;
    if (identity is SessionExercise) {
      exercise = identity;
    } else if (identity is int) {
      final library = await (db.select(
        db.exercises,
      )..where((e) => e.id.equals(identity))).getSingleOrNull();
      if (library == null) return null;
      exercise = SessionExercise(
        id: -identity,
        sessionId: 0,
        exerciseId: identity,
        historyKey: identity,
        name: library.name,
        equipment: library.equipment,
        category: library.category,
        notes: '',
        position: 0,
      );
    } else {
      throw ArgumentError('Pass an exercise snapshot or library ID.');
    }
    final cache = _previousCaches[db] ??= {};
    final cacheKey =
        '${ExerciseIdentity.historyKey(exercise)}|${before.microsecondsSinceEpoch}|$excluding';
    if (cache.length > 128) cache.clear();
    final cached = cache[cacheKey];
    if (cached != null) return cached;
    final future = _findPrevious(
      exercise,
      before: before,
      excluding: excluding,
    );
    cache[cacheKey] = future;
    try {
      return await future;
    } catch (_) {
      cache.remove(cacheKey);
      rethrow;
    }
  }

  Future<PreviousPerformance?> _findPrevious(
    SessionExercise exercise, {
    required DateTime before,
    int? excluding,
  }) async {
    final canonical = ExerciseIdentity.canonicalId(exercise);
    final names = {
      ...ExerciseIdentity.namesFor(canonical).map((n) => n.toLowerCase()),
      exercise.name.toLowerCase(),
    };
    final numeric = exercise.historyKey ?? exercise.exerciseId;
    var candidates =
        db.sessionExercises.masteryExerciseId.equals(canonical) |
        db.sessionExercises.name.lower().isIn(names);
    if (numeric != null)
      candidates =
          candidates |
          db.sessionExercises.historyKey.equals(numeric) |
          db.sessionExercises.exerciseId.equals(numeric);
    final query =
        db.select(db.sessionSets).join([
          innerJoin(
            db.sessionExercises,
            db.sessionExercises.id.equalsExp(db.sessionSets.sessionExerciseId),
          ),
          innerJoin(
            db.workoutSessions,
            db.workoutSessions.id.equalsExp(db.sessionExercises.sessionId),
          ),
        ])..where(
          candidates &
              db.sessionSets.isCompleted.equals(true) &
              db.workoutSessions.completedAt.isNotNull() &
              db.workoutSessions.completedAt.isSmallerOrEqualValue(before),
        );
    if (excluding != null)
      query.where(db.workoutSessions.id.equals(excluding).not());
    query.where(
      const CustomExpression<bool>(
        'NOT EXISTS (SELECT 1 FROM level_attempts a '
        'WHERE a.session_id = workout_sessions.id AND a.is_abandoned = 1)',
      ),
    );
    query.orderBy([
      OrderingTerm.desc(db.workoutSessions.completedAt),
      OrderingTerm.desc(db.workoutSessions.id),
      OrderingTerm.asc(db.sessionExercises.position),
      OrderingTerm.asc(db.sessionSets.position),
      OrderingTerm.asc(db.sessionSets.id),
    ]);
    final key = ExerciseIdentity.historyKey(exercise);
    WorkoutSession? latest;
    SessionExercise? performed;
    final sets = <SessionSet>[];
    for (final row in await query.get()) {
      final ex = row.readTable(db.sessionExercises);
      final set = row.readTable(db.sessionSets);
      final session = row.readTable(db.workoutSessions);
      if (ExerciseIdentity.historyKey(ex) != key ||
          !isValidRecordedSet(ex, set))
        continue;
      if (latest != null && latest.id != session.id) break;
      latest ??= session;
      performed ??= ex;
      sets.add(set);
    }
    if (latest == null) return null;
    return PreviousPerformance(
      name: latest.name,
      equipment: performed!.equipment,
      perHand: ExerciseIdentity.perHand(performed),
      completedAt: latest.completedAt!,
      sets: sets,
    );
  }

  Future<void> updateField(
    int sessionId,
    int setId,
    SetField field,
    num? value,
  ) => db.transaction(() async {
    await _requireActive(sessionId);
    final set = await _requireSet(sessionId, setId);
    if (value != null &&
        (!value.isFinite ||
            value < 0 ||
            ((field == SetField.reps || field == SetField.holdSeconds) &&
                (value is! int || value > 1000000000)))) {
      throw ArgumentError(
        'Enter a finite, nonnegative ${field == SetField.reps || field == SetField.holdSeconds ? 'whole number' : 'number'}.',
      );
    }
    final old = switch (field) {
      SetField.reps => set.reps,
      SetField.weightKg => set.weightKg,
      SetField.assistanceKg => set.assistanceKg,
      SetField.holdSeconds => set.holdSeconds,
    };
    final exercise = await _requireExercise(sessionId, set.sessionExerciseId);
    final updatedSet = switch (field) {
      SetField.reps => set.copyWith(reps: Value(value as int?)),
      SetField.weightKg => set.copyWith(weightKg: Value(value?.toDouble())),
      SetField.assistanceKg => set.copyWith(
        assistanceKg: Value(value?.toDouble()),
      ),
      SetField.holdSeconds => set.copyWith(holdSeconds: Value(value as int?)),
    };
    final autoCompleted = hasRequiredSetInputs(exercise, updatedSet);
    if (old == value && set.isCompleted == autoCompleted) return;
    final patch = switch (field) {
      SetField.reps => SessionSetsCompanion(
        reps: Value(value as int?),
        isCompleted: Value(autoCompleted),
      ),
      SetField.weightKg => SessionSetsCompanion(
        weightKg: Value(value?.toDouble()),
        isCompleted: Value(autoCompleted),
      ),
      SetField.assistanceKg => SessionSetsCompanion(
        assistanceKg: Value(value?.toDouble()),
        isCompleted: Value(autoCompleted),
      ),
      SetField.holdSeconds => SessionSetsCompanion(
        holdSeconds: Value(value as int?),
        isCompleted: Value(autoCompleted),
      ),
    };
    await (db.update(
      db.sessionSets,
    )..where((s) => s.id.equals(setId))).write(patch);
  });

  Future<void> setCompleted(int sessionId, int setId, bool completed) =>
      db.transaction(() async {
        await _requireActive(sessionId);
        final set = await _requireSet(sessionId, setId);
        if (completed) {
          final exercise = await (db.select(
            db.sessionExercises,
          )..where((e) => e.id.equals(set.sessionExerciseId))).getSingle();
          validateCompletedSet(exercise, set);
        }
        await (db.update(db.sessionSets)..where((s) => s.id.equals(setId)))
            .write(SessionSetsCompanion(isCompleted: Value(completed)));
      });

  Future<void> finish(int sessionId) => db.transaction(() async {
    final session = await _requireSession(sessionId);
    if (session.completedAt != null) return;
    final snapshot = await load(sessionId);
    if (snapshot!.completedCount == 0) {
      throw StateError(
        'Complete at least one set before finishing the workout.',
      );
    }
    await (db.update(
      db.workoutSessions,
    )..where((s) => s.id.equals(sessionId) & s.completedAt.isNull())).write(
      WorkoutSessionsCompanion(
        completedAt: Value(DateTime.now()),
        activeSlot: const Value(null),
      ),
    );
    await ChallengeRepository(db).refresh(sessionId: sessionId);
    invalidatePrevious(db);
  });

  Future<void> discard(int sessionId) => db.transaction(() async {
    await _requireActive(sessionId);
    await (db.delete(
      db.workoutSessions,
    )..where((s) => s.id.equals(sessionId) & s.completedAt.isNull())).go();
  });

  Future<int> addSet(int sessionId, int entryId) => db.transaction(() async {
    await _requireActive(sessionId);
    await _requireNotMastery(sessionId);
    await _requireExercise(sessionId, entryId);
    final sets =
        await (db.select(db.sessionSets)
              ..where((s) => s.sessionExerciseId.equals(entryId))
              ..orderBy([(s) => OrderingTerm.desc(s.position)]))
            .get();
    final last = sets.firstOrNull;
    return db
        .into(db.sessionSets)
        .insert(
          SessionSetsCompanion.insert(
            sessionExerciseId: entryId,
            position: (last?.position ?? -1) + 1,
            targetReps: Value(last?.targetReps),
            targetRepsMax: Value(last?.targetRepsMax),
            targetWeightKg: Value(last?.targetWeightKg),
            targetAssistanceKg: Value(last?.targetAssistanceKg),
            targetHoldSeconds: Value(last?.targetHoldSeconds),
          ),
        );
  });

  Future<void> deleteSet(int sessionId, int setId) => db.transaction(() async {
    await _requireActive(sessionId);
    await _requireNotMastery(sessionId);
    await _requireSet(sessionId, setId);
    await (db.delete(db.sessionSets)..where((s) => s.id.equals(setId))).go();
  });

  Future<int> addExercise(int sessionId, int exerciseId) => db.transaction(
    () async {
      await _requireActive(sessionId);
      await _requireNotMastery(sessionId);
      final exercise = await (db.select(
        db.exercises,
      )..where((e) => e.id.equals(exerciseId))).getSingleOrNull();
      if (exercise == null) throw StateError('This exercise no longer exists.');
      final entries = await (db.select(
        db.sessionExercises,
      )..where((e) => e.sessionId.equals(sessionId))).get();
      final position = entries.fold(
        0,
        (n, e) => e.position >= n ? e.position + 1 : n,
      );
      final id = await _insertExercise(sessionId, exercise, position);
      await db
          .into(db.sessionSets)
          .insert(
            SessionSetsCompanion.insert(sessionExerciseId: id, position: 0),
          );
      return id;
    },
  );

  static bool _hasRecordedPerformance(List<SessionSet> sets) => sets.any(
    (s) =>
        s.isCompleted ||
        s.reps != null ||
        s.weightKg != null ||
        s.assistanceKg != null ||
        s.holdSeconds != null,
  );

  Future<void> swapExercise({
    required int sessionId,
    required int sessionExerciseId,
    required ExerciseSwapAlternative alternative,
    bool rememberPreference = false,
  }) => db.transaction(() async {
    await _requireActive(sessionId);
    final exercise = await _requireExercise(sessionId, sessionExerciseId);
    final sets =
        await (db.select(db.sessionSets)
              ..where((s) => s.sessionExerciseId.equals(sessionExerciseId))
              ..orderBy([(s) => OrderingTerm.asc(s.position)]))
            .get();

    if (_hasRecordedPerformance(sets)) {
      throw StateError(
        'Cannot swap ${exercise.name} after sets have been logged. Clear logged sets first to protect your training history.',
      );
    }

    // 1. Capture or preserve original targets & metadata
    final existingSwap = ExerciseSwapInfo.tryParse(exercise.notes);
    final ExerciseSwapInfo swapInfo;
    if (existingSwap != null) {
      swapInfo = existingSwap.copyWith(
        currentAlternativeId: alternative.id,
        currentAlternativeName: alternative.name,
        isApproved: alternative.isApproved,
      );
    } else {
      final origId =
          exercise.masteryExerciseId != null &&
              exercise.masteryExerciseId!.trim().isNotEmpty
          ? exercise.masteryExerciseId!.trim()
          : ExerciseIdentity.canonicalId(exercise);
      swapInfo = ExerciseSwapInfo(
        originalActualMasteryId: exercise.masteryExerciseId,
        hasIdentitySnapshot: true,
        originalMasteryId: origId,
        originalName: exercise.name,
        originalEquipment: exercise.equipment,
        originalCategory: exercise.category,
        originalNotes: exercise.notes,
        currentAlternativeId: alternative.id,
        currentAlternativeName: alternative.name,
        isApproved: alternative.isApproved,
        originalSetTargets: [
          for (final s in sets)
            OriginalSetTarget(
              position: s.position,
              targetReps: s.targetReps,
              targetRepsMax: s.targetRepsMax,
              targetWeightKg: s.targetWeightKg,
              targetAssistanceKg: s.targetAssistanceKg,
              targetHoldSeconds: s.targetHoldSeconds,
            ),
        ],
      );
    }

    // 2. Update SessionExercise
    final newNotes = ExerciseSwapInfo.embedInNotes(
      swapInfo.originalNotes,
      swapInfo,
    );
    await (db.update(
      db.sessionExercises,
    )..where((e) => e.id.equals(sessionExerciseId))).write(
      SessionExercisesCompanion(
        name: Value(alternative.name),
        masteryExerciseId: Value(alternative.id),
        equipment: Value(alternative.equipment),
        category: Value(alternative.category),
        notes: Value(newNotes),
      ),
    );

    // 3. Update SessionSets targets (never transfer arbitrary weights from previous exercise)
    final isBw =
        alternative.equipment.toLowerCase().contains('bodyweight') ||
        alternative.equipment.toLowerCase().contains('pull-up bar');
    for (final s in sets) {
      final newWeight = alternative.targetWeightKg ?? (isBw ? null : 0.0);
      final newReps = alternative.targetReps ?? s.targetReps;
      final newHold = alternative.targetHoldSeconds;

      await (db.update(
        db.sessionSets,
      )..where((set) => set.id.equals(s.id))).write(
        SessionSetsCompanion(
          targetReps: Value(newReps),
          targetRepsMax: const Value(null),
          targetAssistanceKg: const Value(null),
          targetWeightKg: Value(newWeight),
          targetHoldSeconds: Value(newHold),
        ),
      );
    }

    if (rememberPreference) {
      await ExerciseSwapPreferencesService.instance.setPreferredAlternative(
        db,
        swapInfo.originalMasteryId,
        alternative.id,
      );
    }
  });

  Future<void> undoSwapExercise({
    required int sessionId,
    required int sessionExerciseId,
  }) => db.transaction(() async {
    await _requireActive(sessionId);
    final exercise = await _requireExercise(sessionId, sessionExerciseId);
    final swapInfo = ExerciseSwapInfo.tryParse(exercise.notes);
    if (swapInfo == null) return;

    final sets = await (db.select(
      db.sessionSets,
    )..where((s) => s.sessionExerciseId.equals(sessionExerciseId))).get();

    if (_hasRecordedPerformance(sets)) {
      throw StateError(
        'Cannot undo swap after sets have been logged for ${exercise.name}. Clear logged sets first.',
      );
    }

    // Restore SessionExercise
    await (db.update(
      db.sessionExercises,
    )..where((e) => e.id.equals(sessionExerciseId))).write(
      SessionExercisesCompanion(
        name: Value(swapInfo.originalName),
        masteryExerciseId: Value(
          swapInfo.hasIdentitySnapshot
              ? swapInfo.originalActualMasteryId
              : (exercise.historyKey != null
                    ? null
                    : swapInfo.originalMasteryId),
        ),
        equipment: Value(swapInfo.originalEquipment),
        category: Value(swapInfo.originalCategory),
        notes: Value(swapInfo.originalNotes),
      ),
    );

    // Restore SessionSets targets
    final targetMap = {
      for (final t in swapInfo.originalSetTargets) t.position: t,
    };

    for (final s in sets) {
      final orig = targetMap[s.position];
      if (orig != null) {
        await (db.update(
          db.sessionSets,
        )..where((set) => set.id.equals(s.id))).write(
          SessionSetsCompanion(
            targetReps: Value(orig.targetReps),
            targetRepsMax: Value(orig.targetRepsMax),
            targetWeightKg: Value(orig.targetWeightKg),
            targetAssistanceKg: Value(orig.targetAssistanceKg),
            targetHoldSeconds: Value(orig.targetHoldSeconds),
          ),
        );
      }
    }
  });

  Future<void> removeExercise(int sessionId, int entryId) =>
      db.transaction(() async {
        await _requireActive(sessionId);
        await _requireNotMastery(sessionId);
        await _requireExercise(sessionId, entryId);
        await (db.delete(
          db.sessionExercises,
        )..where((e) => e.id.equals(entryId))).go();
      });

  Future<void> reorderExercises(int sessionId, List<int> ids) =>
      db.transaction(() async {
        await _requireActive(sessionId);
        await _requireNotMastery(sessionId);
        final entries = await (db.select(
          db.sessionExercises,
        )..where((e) => e.sessionId.equals(sessionId))).get();
        _validateOrder(ids, entries.map((e) => e.id).toSet());
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.sessionExercises)
                ..where((e) => e.id.equals(ids[i])))
              .write(SessionExercisesCompanion(position: Value(i)));
        }
      });

  Future<void> reorderSets(int sessionId, int entryId, List<int> ids) =>
      db.transaction(() async {
        await _requireActive(sessionId);
        await _requireNotMastery(sessionId);
        await _requireExercise(sessionId, entryId);
        final sets = await (db.select(
          db.sessionSets,
        )..where((s) => s.sessionExerciseId.equals(entryId))).get();
        _validateOrder(ids, sets.map((s) => s.id).toSet());
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.sessionSets)..where((s) => s.id.equals(ids[i])))
              .write(SessionSetsCompanion(position: Value(i)));
        }
      });

  Future<int> _insertExercise(int sessionId, Exercise exercise, int position) =>
      db
          .into(db.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              sessionId: sessionId,
              exerciseId: Value(exercise.id),
              historyKey: Value(exercise.id),
              name: exercise.name,
              category: exercise.category,
              equipment: exercise.equipment,
              position: position,
            ),
          );

  Future<WorkoutSession> _requireSession(int id) async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (session == null) throw StateError('This workout no longer exists.');
    return session;
  }

  Future<void> _requireActive(int id) async {
    if ((await _requireSession(id)).completedAt != null) {
      throw StateError('This workout is already finished.');
    }
  }

  Future<void> _requireNotMastery(int sessionId) async {
    final session = await _requireSession(sessionId);
    final exercises = await (db.select(
      db.sessionExercises,
    )..where((e) => e.sessionId.equals(sessionId))).get();
    if (isMasterySession(session, exercises)) {
      throw StateError(
        'Mastery level structure is locked. Complete the prescribed exercises and sets.',
      );
    }
  }

  Future<SessionExercise> _requireExercise(int sessionId, int entryId) async {
    final exercise =
        await (db.select(db.sessionExercises)..where(
              (e) => e.id.equals(entryId) & e.sessionId.equals(sessionId),
            ))
            .getSingleOrNull();
    if (exercise == null) {
      throw StateError('This exercise no longer belongs to this workout.');
    }
    return exercise;
  }

  Future<SessionSet> _requireSet(int sessionId, int setId) async {
    final set = await (db.select(
      db.sessionSets,
    )..where((s) => s.id.equals(setId))).getSingleOrNull();
    if (set == null) throw StateError('This set no longer exists.');
    await _requireExercise(sessionId, set.sessionExerciseId);
    return set;
  }

  void _validateOrder(List<int> ids, Set<int> actual) {
    if (ids.length != actual.length ||
        ids.toSet().length != ids.length ||
        !actual.containsAll(ids)) {
      throw ArgumentError('The list changed. Reload and try again.');
    }
  }
}
