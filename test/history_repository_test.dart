import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/core/database/database_providers.dart';
import 'package:forge_fitness/features/history/data/history_providers.dart';
import 'package:forge_fitness/features/history/data/history_repository.dart';
import 'package:forge_fitness/features/history/data/training_archive.dart';
import 'package:forge_fitness/features/progress/data/exercise_analytics.dart';
import 'package:forge_fitness/features/progress/data/progress_providers.dart';
import 'package:forge_fitness/features/workout/data/workout_repository.dart';

import 'workout_fixtures.dart';

Future<CompletedWorkout> completeTestWorkout(
  AppDatabase db,
  int templateId,
) async {
  final workouts = WorkoutRepository(db);
  final id = await workouts.start(templateId);
  final draft = (await workouts.load(id))!;
  final set = draft.setsFor(draft.exercises.first.id).single;
  await workouts.updateField(id, set.id, SetField.reps, 8);
  await workouts.updateField(id, set.id, SetField.weightKg, 20);
  await workouts.setCompleted(id, set.id, true);
  await workouts.finish(id);
  return (await HistoryRepository(db).load()).session(id)!;
}

void main() {
  AppDatabase memoryDatabase() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  test('Archive excludes active workouts and keeps incomplete sets out of analytics', () async {
    final db = memoryDatabase();
    final repo = HistoryRepository(db);
    expect((await repo.load()).workouts, isEmpty);
    final fixture = await createWorkoutTemplate(db);
    await WorkoutRepository(db).start(fixture.templateId);
    expect((await repo.load()).workouts, isEmpty);
    final completed = await completeTestWorkout(db, fixture.templateId);
    final archive = await repo.load();
    expect(archive.workouts, hasLength(1));
    expect(completed.sets, hasLength(2));
    expect(completed.completedCount, 1);
    final stats = calculateAnalytics(
      archive,
      exerciseHistoryKey(completed.exercises.first),
      ProgressRange.allTime,
      DateTime.now(),
    );
    expect(stats.totalVolume, 160);
    expect(stats.records[ProgressMetric.hold], isNull);
  });

  test('Historical edits preserve stable IDs, exercise snapshots, targets and template data', () async {
    final db = memoryDatabase();
    final fixture = await createWorkoutTemplate(db);
    final original = await completeTestWorkout(db, fixture.templateId);
    final repo = HistoryRepository(db);
    final existing = original.sets.firstWhere((s) => s.isCompleted);
    final edited = [
      for (final set in original.sets)
        set.id == existing.id
            ? set.copyWith(reps: const Value(10), weightKg: const Value(25))
            : set,
    ];
    await repo.save(
      original: original,
      name: 'Edited workout',
      notes: 'Felt strong',
      completedAt: DateTime(2026, 1, 2, 19),
      sets: edited,
    );
    final saved = (await repo.load()).workouts.single;
    expect(saved.session.id, original.session.id);
    expect(saved.session.name, 'Edited workout');
    expect(saved.session.notes, 'Felt strong');
    expect(saved.day, DateTime(2026, 1, 2));
    expect(
      saved.session.startedAt.isAfter(saved.session.completedAt!),
      isFalse,
    );
    expect(saved.exercises, original.exercises);
    expect(
      saved.sets.map((s) => s.id).toSet(),
      original.sets.map((s) => s.id).toSet(),
    );
    final actual = saved.sets.firstWhere((s) => s.id == existing.id);
    expect((actual.reps, actual.weightKg, actual.targetWeightKg), (10, 25, 15));
    expect((await db.select(db.templateSets).get()).first.weightKg, 15);
    final analytics = calculateAnalytics(
      await repo.load(),
      exerciseHistoryKey(saved.exercises.first),
      ProgressRange.allTime,
      DateTime.now(),
    );
    expect(analytics.totalVolume, 250);
    expect(analytics.records[ProgressMetric.weight], 25);
  });

  test('Adding, deleting and reordering historical sets commits atomically without duplicate records', () async {
    final db = memoryDatabase();
    final fixture = await createWorkoutTemplate(db);
    final original = await completeTestWorkout(db, fixture.templateId);
    final completed = original.sets.firstWhere((s) => s.isCompleted);
    final added = SessionSet(
      id: -1,
      sessionExerciseId: completed.sessionExerciseId,
      position: 0,
      reps: 5,
      weightKg: 30,
      isCompleted: true,
    );
    await HistoryRepository(db).save(
      original: original,
      name: original.session.name,
      notes: 'Two sets',
      completedAt: original.session.completedAt!,
      sets: [added, completed.copyWith(position: 1)],
    );
    final saved = (await HistoryRepository(db).load()).workouts.single;
    expect(saved.sets, hasLength(2));
    expect(saved.sets.every((s) => s.id > 0), isTrue);
    expect(saved.sets.map((s) => s.id).toSet(), hasLength(2));
    expect(saved.setsFor(completed.sessionExerciseId).map((s) => s.weightKg), [
      30,
      20,
    ]);
    expect(saved.setsFor(original.exercises.last.id), isEmpty);
    expect(saved.exercises, original.exercises);
    expect(await db.select(db.workoutSessions).get(), hasLength(1));
  });

  test('Invalid and stale edits cannot partially overwrite history', () async {
    final db = memoryDatabase();
    final fixture = await createWorkoutTemplate(db);
    final original = await completeTestWorkout(db, fixture.templateId);
    final repo = HistoryRepository(db);
    Future<void> save(List<SessionSet> sets, {DateTime? date}) => repo.save(
      original: original,
      name: 'Must not leak',
      notes: 'Must not leak',
      completedAt: date ?? original.session.completedAt!,
      sets: sets,
    );
    await expectLater(
      save([original.sets.first, original.sets.first]),
      throwsArgumentError,
    );
    await expectLater(
      save([original.sets.first.copyWith(weightKg: const Value(double.nan))]),
      throwsArgumentError,
    );
    await expectLater(
      save(original.sets.map((s) => s.copyWith(isCompleted: false)).toList()),
      throwsStateError,
    );
    await expectLater(
      save([original.sets.first.copyWith(sessionExerciseId: 99999)]),
      throwsArgumentError,
    );
    await expectLater(
      save([
        original.sets.first.copyWith(
          sessionExerciseId: original.exercises.last.id,
        ),
      ]),
      throwsArgumentError,
    );
    await expectLater(
      save(original.sets, date: DateTime.now().add(const Duration(days: 1))),
      throwsArgumentError,
    );
    final unchanged = (await repo.load()).workouts.single;
    expect(unchanged.session, original.session);
    expect(unchanged.sets, original.sets);
    await repo.save(
      original: original,
      name: 'Newer edit',
      notes: '',
      completedAt: original.session.completedAt!,
      sets: original.sets,
    );
    await expectLater(save(original.sets), throwsStateError);
    expect((await repo.load()).workouts.single.session.name, 'Newer edit');
  });

  test('Riverpod recalculates analytics and PRs after historical edits and deletion', () async {
    final db = memoryDatabase();
    final fixture = await createWorkoutTemplate(db);
    final original = await completeTestWorkout(db, fixture.templateId);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final archiveSubscription = container.listen(
      trainingArchiveProvider,
      (_, _) {},
    );
    addTearDown(archiveSubscription.close);
    await container.read(trainingArchiveProvider.future);
    final request = (
      key: exerciseHistoryKey(original.exercises.first),
      range: ProgressRange.allTime,
      day: trainingDay(DateTime.now()),
    );
    final analyticsSubscription = container.listen(
      exerciseAnalyticsProvider(request),
      (_, _) {},
    );
    addTearDown(analyticsSubscription.close);
    expect(
      container
          .read(exerciseAnalyticsProvider(request))
          .records[ProgressMetric.weight],
      20,
    );
    final edited = Completer<void>();
    final updateSubscription = container.listen(trainingArchiveProvider, (
      _,
      value,
    ) {
      if (value.asData?.value.workouts.firstOrNull?.session.notes == 'Edited' &&
          !edited.isCompleted) {
        edited.complete();
      }
    });
    addTearDown(updateSubscription.close);
    await HistoryRepository(db).save(
      original: original,
      name: original.session.name,
      notes: 'Edited',
      completedAt: original.session.completedAt!,
      sets: original.sets
          .map((s) => s.isCompleted ? s.copyWith(weightKg: const Value(30)) : s)
          .toList(),
    );
    await edited.future;
    expect(
      container
          .read(exerciseAnalyticsProvider(request))
          .records[ProgressMetric.weight],
      30,
    );
    expect(container.read(exerciseAnalyticsProvider(request)).totalVolume, 240);
    final deleted = Completer<void>();
    final deleteSubscription = container.listen(trainingArchiveProvider, (
      _,
      value,
    ) {
      if (value.asData?.value.workouts.isEmpty == true &&
          !deleted.isCompleted) {
        deleted.complete();
      }
    });
    addTearDown(deleteSubscription.close);
    await HistoryRepository(db).deleteSession(original.session.id);
    await deleted.future;
    expect(
      container
          .read(exerciseAnalyticsProvider(request))
          .records[ProgressMetric.weight],
      isNull,
    );
    expect(container.read(exerciseAnalyticsProvider(request)).points, isEmpty);
    expect(await db.select(db.sessionExercises).get(), isEmpty);
    expect(await db.select(db.sessionSets).get(), isEmpty);
    expect(await db.select(db.workoutTemplates).get(), hasLength(1));
  });

  test(
    'History deletion is idempotent and cannot remove an active workout',
    () async {
      final db = memoryDatabase();
      final fixture = await createWorkoutTemplate(db);
      final completed = await completeTestWorkout(db, fixture.templateId);
      final active = await WorkoutRepository(db).start(fixture.templateId);
      final repo = HistoryRepository(db);
      await expectLater(repo.deleteSession(active), throwsStateError);
      await repo.deleteSession(completed.session.id);
      await repo.deleteSession(completed.session.id);
      expect((await WorkoutRepository(db).findActive())?.id, active);
      expect((await repo.load()).workouts, isEmpty);
      expect((await WorkoutRepository(db).load(active))!.sets, hasLength(2));
    },
  );

  test(
    'Edited historical dates and notes survive a database restart',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'forge_history_test_',
      );
      final file = File('${directory.path}/history.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final fixture = await createWorkoutTemplate(db);
        final original = await completeTestWorkout(db, fixture.templateId);
        await HistoryRepository(db).save(
          original: original,
          name: 'Saved history',
          notes: 'Persistent note',
          completedAt: DateTime(2026, 1, 5),
          sets: original.sets,
        );
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        final saved = (await HistoryRepository(db).load()).workouts.single;
        expect(
          (saved.session.name, saved.session.notes, saved.day),
          ('Saved history', 'Persistent note', DateTime(2026, 1, 5)),
        );
        expect(saved.exercises.first.name, 'Dumbbell Press');
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
