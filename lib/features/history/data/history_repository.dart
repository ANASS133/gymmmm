import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../challenges/data/challenge_repository.dart';
import '../../workout/data/workout_repository.dart';
import '../../workout/data/workout_exercise_rules.dart';
import 'training_archive.dart';

class HistoryRepository {
  HistoryRepository(this.db);
  final AppDatabase db;

  Stream<TrainingArchive> watchArchive() => db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.workoutSessions,
          db.sessionExercises,
          db.sessionSets,
          db.levelAttempts,
          db.levelProgressRecords,
        },
      )
      .watch()
      .asyncMap((_) => load());

  Future<TrainingArchive> load() => _read();

  Future<TrainingArchive> _read({int? sessionId}) => db.transaction(() async {
    final sessions =
        await (db.select(db.workoutSessions)
              ..where(
                (s) => sessionId == null
                    ? const Constant(true)
                    : s.id.equals(sessionId),
              )
              ..orderBy([
                (s) => OrderingTerm.desc(s.completedAt),
                (s) => OrderingTerm.desc(s.startedAt),
                (s) => OrderingTerm.desc(s.id),
              ]))
            .get();
    if (sessions.isEmpty) return const TrainingArchive([]);
    final sessionIds = sessions.map((s) => s.id).toList();
    final exercises =
        await (db.select(db.sessionExercises)
              ..where((e) => e.sessionId.isIn(sessionIds))
              ..orderBy([
                (e) => OrderingTerm.asc(e.position),
                (e) => OrderingTerm.asc(e.id),
              ]))
            .get();
    final sets = exercises.isEmpty
        ? <SessionSet>[]
        : await (db.select(db.sessionSets)
                ..where(
                  (s) => s.sessionExerciseId.isIn(exercises.map((e) => e.id)),
                )
                ..orderBy([
                  (s) => OrderingTerm.asc(s.position),
                  (s) => OrderingTerm.asc(s.id),
                ]))
              .get();
    final attempts =
        await (db.select(db.levelAttempts)
              ..where((a) => a.sessionId.isIn(sessionIds))
              ..orderBy([
                (a) => OrderingTerm.desc(a.completedAt),
                (a) => OrderingTerm.desc(a.id),
              ]))
            .get();
    final skippedProgress =
        await (db.select(db.levelProgressRecords)
              ..where(
                (p) =>
                    p.autoSkippedBySessionId.isNotNull() |
                    p.autoSkippedByAttemptId.isNotNull(),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.levelNumber)]))
            .get();

    final exercisesBySession = <int, List<SessionExercise>>{};
    final setsBySession = <int, List<SessionSet>>{};
    final attemptBySession = <int, LevelAttempt>{};
    final skippedBySession = <int, List<LevelProgressRecord>>{};
    final skippedByAttempt = <int, List<LevelProgressRecord>>{};

    final owners = {
      for (final exercise in exercises) exercise.id: exercise.sessionId,
    };
    for (final exercise in exercises) {
      exercisesBySession
          .putIfAbsent(exercise.sessionId, () => [])
          .add(exercise);
    }
    for (final set in sets) {
      setsBySession
          .putIfAbsent(owners[set.sessionExerciseId]!, () => [])
          .add(set);
    }
    for (final att in attempts) {
      final sid = att.sessionId;
      if (sid != null) {
        attemptBySession.putIfAbsent(sid, () => att);
      }
    }
    for (final rec in skippedProgress) {
      if (rec.autoSkippedBySessionId != null) {
        skippedBySession
            .putIfAbsent(rec.autoSkippedBySessionId!, () => [])
            .add(rec);
      }
      if (rec.autoSkippedByAttemptId != null) {
        skippedByAttempt
            .putIfAbsent(rec.autoSkippedByAttemptId!, () => [])
            .add(rec);
      }
    }

    final allWorkouts =
        <CompletedWorkout>[
          for (final session in sessions)
            () {
              final att = attemptBySession[session.id];
              final combinedSkipped = <String, LevelProgressRecord>{
                for (final r in skippedBySession[session.id] ?? const [])
                  '${r.trackId}_${r.levelId}': r,
                if (att != null)
                  for (final r in skippedByAttempt[att.id] ?? const [])
                    '${r.trackId}_${r.levelId}': r,
              };
              final skippedList = combinedSkipped.values.toList()
                ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
              return CompletedWorkout(
                session: session,
                exercises: exercisesBySession[session.id] ?? [],
                sets: setsBySession[session.id] ?? [],
                attempt: att,
                autoSkippedLevels: skippedList,
              );
            }(),
        ]..sort((a, b) {
          final dateCmp = b.effectiveDate.compareTo(a.effectiveDate);
          return dateCmp != 0 ? dateCmp : b.session.id.compareTo(a.session.id);
        });

    final completedOnly = allWorkouts
        .where((w) => w.isFinished && !(w.attempt?.isAbandoned ?? false))
        .toList();
    return TrainingArchive(completedOnly, allWorkouts: allWorkouts);
  });

  Future<void> save({
    required CompletedWorkout original,
    required String name,
    required String notes,
    required DateTime completedAt,
    required List<SessionSet> sets,
  }) => db.transaction(() async {
    final current = (await _read(sessionId: original.session.id))
        .session(original.session.id);
    if (current == null) {
      throw StateError('This completed session no longer exists.');
    }
    if (!_sameVersion(current, original)) {
      throw StateError(
        'This session changed. Reopen it before saving your edits.',
      );
    }
    if (name.trim().isEmpty || name.trim().length > 120) {
      throw ArgumentError('Session name must contain 1 to 120 characters.');
    }
    if (notes.length > 2000) {
      throw ArgumentError('Notes must be at most 2000 characters.');
    }
    final now = DateTime.now();
    if (completedAt.isBefore(DateTime(1970)) || completedAt.isAfter(now)) {
      throw ArgumentError('Choose a workout date on or before today.');
    }
    final entries = {for (final e in current.exercises) e.id: e};
    final oldIds = current.sets.map((s) => s.id).toSet();
    final ids = sets.map((s) => s.id).toSet();
    if (ids.length != sets.length ||
        sets.any(
          (s) =>
              !entries.containsKey(s.sessionExerciseId) ||
              (s.id > 0 && !oldIds.contains(s.id)),
        )) {
      throw ArgumentError('A set does not belong to this session.');
    }
    if (!sets.any((s) => s.isCompleted)) {
      throw StateError(
        'Keep at least one completed set, or delete the session instead.',
      );
    }
    for (final set in sets) {
      if ([
            set.reps,
            set.weightKg,
            set.assistanceKg,
            set.holdSeconds,
          ].any((v) => v != null && (!v.isFinite || v < 0)) ||
          (set.reps ?? 0) > 1000000000 ||
          (set.holdSeconds ?? 0) > 1000000000) {
        throw ArgumentError('Set values must be finite, nonnegative numbers.');
      }
      if (set.id > 0 &&
          current.sets.firstWhere((s) => s.id == set.id).sessionExerciseId !=
              set.sessionExerciseId) {
        throw ArgumentError('A set cannot move to another exercise.');
      }
      if (set.isCompleted) {
        validateCompletedSet(entries[set.sessionExerciseId]!, set);
      }
    }
    final deleted = oldIds.difference(ids);
    if (deleted.isNotEmpty) {
      await (db.delete(db.sessionSets)..where((s) => s.id.isIn(deleted))).go();
    }
    for (final entry in current.exercises) {
      final ordered =
          sets.where((s) => s.sessionExerciseId == entry.id).toList()
            ..sort((a, b) => a.position.compareTo(b.position));
      for (var i = 0; i < ordered.length; i++) {
        final set = ordered[i];
        final values = SessionSetsCompanion(
          reps: Value(set.reps),
          weightKg: Value(set.weightKg),
          assistanceKg: Value(set.assistanceKg),
          holdSeconds: Value(set.holdSeconds),
          isCompleted: Value(set.isCompleted),
          position: Value(i),
        );
        if (set.id > 0) {
          // Planned targets and exercise snapshots remain untouched by history edits.
          await (db.update(
            db.sessionSets,
          )..where((s) => s.id.equals(set.id))).write(values);
        } else {
          await db
              .into(db.sessionSets)
              .insert(values.copyWith(sessionExerciseId: Value(entry.id)));
        }
      }
    }
    await (db.update(db.workoutSessions)..where(
          (s) => s.id.equals(current.session.id) & s.completedAt.isNotNull(),
        ))
        .write(
          WorkoutSessionsCompanion(
            name: Value(name.trim()),
            notes: Value(notes.trim()),
            completedAt: Value(completedAt),
            startedAt: current.session.startedAt.isAfter(completedAt)
                ? Value(completedAt)
                : const Value.absent(),
          ),
        );
    await ChallengeRepository(db).refresh(sessionId: current.session.id);
    WorkoutRepository.invalidatePrevious(db);
  });

  Future<void> deleteSession(int id) => db.transaction(() async {
    final session = await (db.select(
      db.workoutSessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (session == null) return;
    if (session.completedAt == null) {
      throw StateError('Discard in-progress workouts from the workout logger.');
    }
    await (db.delete(
      db.workoutSessions,
    )..where((s) => s.id.equals(id) & s.completedAt.isNotNull())).go();
    await ChallengeRepository(db).refresh(sessionId: id);
    WorkoutRepository.invalidatePrevious(db);
  });

  bool _sameVersion(CompletedWorkout a, CompletedWorkout b) =>
      a.session == b.session &&
      a.exercises.length == b.exercises.length &&
      a.exercises.every((e) => b.exercises.contains(e)) &&
      a.sets.length == b.sets.length &&
      a.sets.every((s) => b.sets.contains(s));
}
