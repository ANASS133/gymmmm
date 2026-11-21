import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'workout_exercise_rules.dart';

enum SetField { reps, weightKg, assistanceKg, holdSeconds }

class PreviousPerformance {
  const PreviousPerformance({
    required this.name,
    required this.equipment,
    required this.completedAt,
    required this.sets,
  });
  final String name;
  final String equipment;
  final DateTime completedAt;
  final List<SessionSet> sets;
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
  final Map<int, PreviousPerformance> previous;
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
    (e) => e.masteryExerciseId != null && e.masteryExerciseId!.trim().isNotEmpty,
  );
}

int? masteryLevelNumberForSession(WorkoutSession session) {
  final nameMatch = RegExp(r'Lvl\s+(\d+)\b').firstMatch(session.name);
  if (nameMatch != null) {
    return int.tryParse(nameMatch.group(1)!);
  }
  final notesMatch = RegExp(r'Level ID:\s*\S+?_L?0*(\d+)\b').firstMatch(
    session.notes,
  );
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
    final previous = <int, PreviousPerformance>{};
    for (final key
        in exercises
            .map((e) => e.historyKey ?? e.exerciseId)
            .whereType<int>()
            .toSet()) {
      final performance = await previousFor(
        key,
        before: session.startedAt,
        excluding: id,
      );
      if (performance != null) previous[key] = performance;
    }
    return WorkoutSnapshot(
      session: session,
      exercises: exercises,
      sets: sets,
      previous: previous,
    );
  });

  // Only explicitly completed sets in finished sessions qualify as performance.
  Future<PreviousPerformance?> previousFor(
    int historyKey, {
    required DateTime before,
    int? excluding,
  }) async {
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
          db.sessionSets.isCompleted.equals(true) &
              db.workoutSessions.completedAt.isNotNull() &
              db.workoutSessions.completedAt.isSmallerOrEqualValue(before) &
              (db.sessionExercises.historyKey.equals(historyKey) |
                  (db.sessionExercises.historyKey.isNull() &
                      db.sessionExercises.exerciseId.equals(historyKey))),
        );
    if (excluding != null) {
      query.where(db.workoutSessions.id.equals(excluding).not());
    }
    query.orderBy([
      OrderingTerm.desc(db.workoutSessions.completedAt),
      OrderingTerm.desc(db.workoutSessions.id),
      OrderingTerm.asc(db.sessionExercises.position),
      OrderingTerm.asc(db.sessionSets.position),
    ]);
    final rows = await query.get();
    if (rows.isEmpty) return null;
    final last = rows.first.readTable(db.workoutSessions);
    return PreviousPerformance(
      name: last.name,
      equipment: rows.first.readTable(db.sessionExercises).equipment,
      completedAt: last.completedAt!,
      sets: [
        for (final row in rows)
          if (row.readTable(db.workoutSessions).id == last.id)
            row.readTable(db.sessionSets),
      ],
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
