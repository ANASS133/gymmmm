import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/program/data/program_repository.dart';
import 'package:forge_fitness/features/workout/data/workout_repository.dart';

import 'workout_fixtures.dart';

void main() {
  WorkoutRepository repository() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return WorkoutRepository(db);
  }

  test(
    'Weighted and assisted completion require their actual load fields',
    () async {
      final repo = repository();
      final fixture = await createWorkoutTemplate(repo.db);
      final id = await repo.start(fixture.templateId);
      final snapshot = (await repo.load(id))!;
      final weighted = snapshot.setsFor(snapshot.exercises.first.id).single.id;
      await repo.updateField(id, weighted, SetField.reps, 8);
      await expectLater(
        repo.setCompleted(id, weighted, true),
        throwsStateError,
      );
      await repo.updateField(id, weighted, SetField.weightKg, 0);
      await repo.setCompleted(id, weighted, true);
      final assistedId = await ProgramRepository(repo.db).saveExercise(
        name: 'Assisted Pull-up',
        muscles: 'Back',
        equipment: 'Assisted machine',
        type: 'Calisthenics',
      );
      final entry = await repo.addExercise(id, assistedId);
      final assisted = (await repo.load(id))!.setsFor(entry).single.id;
      await repo.updateField(id, assisted, SetField.reps, 6);
      await expectLater(
        repo.setCompleted(id, assisted, true),
        throwsStateError,
      );
      await repo.updateField(id, assisted, SetField.assistanceKg, 25);
      await repo.setCompleted(id, assisted, true);
      final actual = (await repo.load(id))!.setsFor(entry).single;
      expect(actual.assistanceKg, 25);
      expect(actual.weightKg, isNull);
      expect(actual.isCompleted, isTrue);
    },
  );

  test('Start snapshots ordered targets, leaves actuals blank and reuses one active session', () async {
    final repo = repository();
    final fixture = await createWorkoutTemplate(repo.db);
    final starts = await Future.wait([
      repo.start(fixture.templateId),
      repo.start(fixture.templateId),
    ]);
    expect(starts[0], starts[1]);
    final snapshot = (await repo.load(starts.first))!;
    expect(snapshot.exercises.map((e) => e.name), ['Dumbbell Press', 'L-sit']);
    expect(
      snapshot.setsFor(snapshot.exercises.first.id).single.targetRepsMax,
      10,
    );
    expect(
      snapshot.setsFor(snapshot.exercises.last.id).single.targetHoldSeconds,
      20,
    );
    expect(
      snapshot.sets.every(
        (s) =>
            s.reps == null &&
            s.weightKg == null &&
            s.holdSeconds == null &&
            !s.isCompleted,
      ),
      isTrue,
    );
    expect(snapshot.exercises.first.historyKey, fixture.weightedId);
    expect(await repo.db.select(repo.db.workoutSessions).get(), hasLength(1));
    expect((await repo.watchActive().first)?.id, starts.first);
    await expectLater(
      repo.db
          .into(repo.db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              name: 'Duplicate',
              startedAt: DateTime.now(),
              activeSlot: const Value(1),
            ),
          ),
      throwsException,
    );
  });

  test('Start is atomic and rejects missing or empty templates', () async {
    final repo = repository();
    await expectLater(repo.start(999), throwsStateError);
    final empty = await ProgramRepository(repo.db).saveTemplate(name: 'Empty');
    await expectLater(repo.start(empty), throwsStateError);
    final fixture = await createWorkoutTemplate(repo.db);
    await repo.db.customStatement(
      "CREATE TRIGGER reject_snapshot BEFORE INSERT ON session_sets BEGIN SELECT RAISE(ABORT, 'test failure'); END",
    );
    await expectLater(repo.start(fixture.templateId), throwsException);
    expect(await repo.findActive(), isNull);
    expect(await repo.db.select(repo.db.sessionExercises).get(), isEmpty);
    expect(await repo.db.select(repo.db.sessionSets).get(), isEmpty);
  });

  test('Fields autosave independently, validate safely, and editing clears explicit completion', () async {
    final repo = repository();
    final fixture = await createWorkoutTemplate(repo.db);
    final id = await repo.start(fixture.templateId);
    var snapshot = (await repo.load(id))!;
    final setId = snapshot.setsFor(snapshot.exercises.first.id).single.id;
    await expectLater(repo.setCompleted(id, setId, true), throwsStateError);
    await Future.wait([
      repo.updateField(id, setId, SetField.reps, 8),
      repo.updateField(id, setId, SetField.weightKg, 12.5),
      repo.updateField(id, setId, SetField.assistanceKg, 2.5),
    ]);
    snapshot = (await repo.load(id))!;
    var set = snapshot.sets.firstWhere((s) => s.id == setId);
    expect(
      (set.reps, set.weightKg, set.assistanceKg, set.isCompleted),
      (8, 12.5, 2.5, false),
    );
    await repo.setCompleted(id, setId, true);
    await repo.updateField(id, setId, SetField.reps, 8);
    expect((await repo.load(id))!.completedCount, 1);
    await repo.updateField(id, setId, SetField.reps, 10);
    expect((await repo.load(id))!.completedCount, 0);
    await repo.updateField(id, setId, SetField.assistanceKg, null);
    await expectLater(
      repo.updateField(id, setId, SetField.reps, 2.5),
      throwsArgumentError,
    );
    await expectLater(
      repo.updateField(id, setId, SetField.weightKg, double.nan),
      throwsArgumentError,
    );
    await expectLater(
      repo.updateField(id, setId, SetField.weightKg, double.infinity),
      throwsArgumentError,
    );
    await expectLater(
      repo.updateField(id, setId, SetField.holdSeconds, -1),
      throwsArgumentError,
    );
    set = (await repo.load(id))!.sets.firstWhere((s) => s.id == setId);
    expect(set.reps, 10);
    expect(set.weightKg, 12.5);
    expect(set.assistanceKg, isNull);
    final hold = snapshot.setsFor(snapshot.exercises.last.id).single.id;
    await expectLater(repo.setCompleted(id, hold, true), throwsStateError);
    await repo.updateField(id, hold, SetField.holdSeconds, 15);
    await repo.setCompleted(id, hold, true);
    expect(
      (await repo.load(id))!.sets.firstWhere((s) => s.id == hold).holdSeconds,
      15,
    );
  });

  test('Finish is idempotent, excludes incomplete performance and freezes session writes', () async {
    final repo = repository();
    final fixture = await createWorkoutTemplate(repo.db);
    final id = await repo.start(fixture.templateId);
    var snapshot = (await repo.load(id))!;
    await expectLater(repo.finish(id), throwsStateError);
    final entry = snapshot.exercises.first.id;
    final setId = snapshot.setsFor(entry).single.id;
    final incomplete = await repo.addSet(id, entry);
    await repo.updateField(id, setId, SetField.reps, 8);
    await repo.updateField(id, setId, SetField.weightKg, 20);
    await repo.setCompleted(id, setId, true);
    await repo.updateField(id, incomplete, SetField.reps, 99);
    expect(
      await repo.previousFor(fixture.weightedId, before: DateTime.now()),
      isNull,
    );
    await repo.finish(id);
    snapshot = (await repo.load(id))!;
    final completedAt = snapshot.session.completedAt;
    await repo.finish(id);
    expect((await repo.load(id))!.session.completedAt, completedAt);
    expect(await repo.findActive(), isNull);
    final previous = (await repo.previousFor(
      fixture.weightedId,
      before: DateTime.now().add(const Duration(days: 1)),
    ))!;
    expect(previous.sets.map((s) => s.id), [setId]);
    expect(previous.sets.single.reps, 8);
    expect(previous.sets.single.weightKg, 20);
    await expectLater(
      repo.updateField(id, setId, SetField.reps, 12),
      throwsStateError,
    );
    await expectLater(repo.setCompleted(id, setId, false), throwsStateError);
    await expectLater(repo.addSet(id, entry), throwsStateError);
    await expectLater(repo.discard(id), throwsStateError);
    final next = await repo.start(fixture.templateId);
    final resumed = (await repo.load(next))!;
    expect(resumed.previous[fixture.weightedId]!.sets.single.id, setId);
    await expectLater(
      repo.updateField(next, setId, SetField.reps, 12),
      throwsStateError,
    );
  });

  test(
    'Exercise and set additions, order, removal and discard preserve templates',
    () async {
      final repo = repository();
      final fixture = await createWorkoutTemplate(repo.db);
      final id = await repo.start(fixture.templateId);
      var snapshot = (await repo.load(id))!;
      final first = snapshot.exercises.first.id;
      final setId = await repo.addSet(id, first);
      final added = await repo.addExercise(id, fixture.holdId);
      snapshot = (await repo.load(id))!;
      final order = snapshot.exercises
          .map((e) => e.id)
          .toList()
          .reversed
          .toList();
      await repo.reorderExercises(id, order);
      final setOrder = snapshot
          .setsFor(first)
          .map((s) => s.id)
          .toList()
          .reversed
          .toList();
      await repo.reorderSets(id, first, setOrder);
      snapshot = (await repo.load(id))!;
      expect(snapshot.exercises.map((e) => e.id), order);
      expect(snapshot.setsFor(first).map((s) => s.id), setOrder);
      expect(
        snapshot.sets.firstWhere((s) => s.id == setId).isCompleted,
        isFalse,
      );
      await expectLater(
        repo.reorderSets(id, first, [setId, setId]),
        throwsArgumentError,
      );
      await repo.deleteSet(id, setId);
      await repo.removeExercise(id, added);
      expect((await repo.load(id))!.exercises, hasLength(2));
      await repo.discard(id);
      expect(await repo.findActive(), isNull);
      expect(await repo.db.select(repo.db.sessionExercises).get(), isEmpty);
      expect(await repo.db.select(repo.db.sessionSets).get(), isEmpty);
      final program = await ProgramRepository(repo.db).load();
      expect(program.templates, hasLength(1));
      expect(program.entries, hasLength(2));
      expect(program.sets, hasLength(2));
    },
  );

  test('Historical snapshots and identity survive program edits and library deletion', () async {
    final repo = repository();
    final fixture = await createWorkoutTemplate(repo.db);
    final id = await repo.start(fixture.templateId);
    final snapshot = (await repo.load(id))!;
    final set = snapshot.setsFor(snapshot.exercises.first.id).single;
    await repo.updateField(id, set.id, SetField.reps, 7);
    await repo.updateField(id, set.id, SetField.weightKg, 12.5);
    await repo.setCompleted(id, set.id, true);
    await repo.finish(id);
    final program = ProgramRepository(repo.db);
    await program.saveExercise(
      id: fixture.weightedId,
      name: 'Renamed',
      muscles: 'Changed',
      equipment: 'Changed',
      type: 'Skill',
    );
    await program.deleteTemplate(fixture.templateId);
    await program.deleteExercise(fixture.weightedId);
    final history = (await repo.load(id))!;
    expect(history.session.name, 'Test training');
    expect(history.exercises.first.name, 'Dumbbell Press');
    expect(history.exercises.first.equipment, 'Dumbbells');
    expect(history.exercises.first.exerciseId, isNull);
    expect(history.exercises.first.historyKey, fixture.weightedId);
    expect(
      history.setsFor(history.exercises.first.id).single.targetWeightKg,
      15,
    );
    expect(
      (await repo.previousFor(
        fixture.weightedId,
        before: DateTime.now().add(const Duration(days: 1)),
      ))!.sets.single.reps,
      7,
    );
  });

  test('File reopen resumes saved actuals and immutable targets after template edits', () async {
    final directory = await Directory.systemTemp.createTemp(
      'forge_resume_test_',
    );
    final file = File('${directory.path}/workout.sqlite');
    var db = AppDatabase.forTesting(NativeDatabase(file));
    try {
      var repo = WorkoutRepository(db);
      final fixture = await createWorkoutTemplate(db);
      final id = await repo.start(fixture.templateId);
      final snapshot = (await repo.load(id))!;
      final set = snapshot.setsFor(snapshot.exercises.first.id).single;
      await repo.updateField(id, set.id, SetField.reps, 9);
      await repo.updateField(id, set.id, SetField.weightKg, 17.5);
      await repo.setCompleted(id, set.id, true);
      await ProgramRepository(db).deleteTemplate(fixture.templateId);
      await db.close();
      db = AppDatabase.forTesting(NativeDatabase(file));
      repo = WorkoutRepository(db);
      expect((await repo.findActive())?.id, id);
      expect(await repo.start(999), id);
      final reopened = (await repo.load(id))!;
      expect(reopened.session.name, 'Test training');
      final actual = reopened.setsFor(reopened.exercises.first.id).single;
      expect(
        (
          actual.reps,
          actual.weightKg,
          actual.isCompleted,
          actual.targetRepsMax,
        ),
        (9, 17.5, true, 10),
      );
      expect(await db.select(db.workoutSessions).get(), hasLength(1));
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    } finally {
      await db.close();
      await directory.delete(recursive: true);
    }
  });

  test(
    'v2 migration retains multiple legacy drafts and stable exercise identity',
    () async {
      final directory = await Directory.systemTemp.createTemp('forge_v2_test_');
      final file = File('${directory.path}/workout.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final fixture = await createWorkoutTemplate(db);
        final repo = WorkoutRepository(db);
        final first = await repo.start(fixture.templateId);
        await db
            .into(db.workoutSessions)
            .insert(
              WorkoutSessionsCompanion.insert(
                name: 'Older legacy draft',
                startedAt: DateTime(2025),
              ),
            );
        await removePhase3Columns(db);
        await db.customStatement('PRAGMA user_version = 2');
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        await db.initialize();
        final upgraded = WorkoutRepository(db);
        expect((await upgraded.findActive())!.id, first);
        expect(
          (await upgraded.load(first))!.exercises.first.historyKey,
          fixture.weightedId,
        );
        expect(await db.select(db.workoutSessions).get(), hasLength(2));
        expect(await db.watchCompletedSessions().first, isEmpty);
        await upgraded.discard(first);
        expect((await upgraded.findActive())!.name, 'Older legacy draft');
        expect(
          await upgraded.start(fixture.templateId),
          (await upgraded.findActive())!.id,
        );
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
