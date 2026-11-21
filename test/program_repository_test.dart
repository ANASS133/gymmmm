import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/program/data/default_program.dart';
import 'package:forge_fitness/features/program/data/program_repository.dart';

import 'workout_fixtures.dart';

void main() {
  ProgramRepository repository() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return ProgramRepository(db);
  }

  test(
    'Default program seeds once, includes all prescriptions and no history',
    () async {
      final repo = repository();
      await Future.wait([repo.seedDefaults(), repo.seedDefaults()]);
      final program = await repo.load();
      expect(program.templates, hasLength(5));
      expect(program.exercises, hasLength(defaultExercises.length));
      expect(
        program.days.map((d) => d.weekday),
        orderedEquals([1, 2, 3, 4, 5, 6, 7]),
      );
      expect(program.templateForDay(4), isNull);
      expect(program.templateForDay(7), isNull);
      for (final plan in defaultProgram) {
        final template = program.templateForDay(plan.day)!;
        expect(template.name, plan.name);
        final entries = program.entriesFor(template.id);
        expect(entries, hasLength(plan.exercises.length));
        for (var i = 0; i < entries.length; i++) {
          final expected = plan.exercises[i];
          expect(
            program.exerciseFor(entries[i].exerciseId).name,
            expected.name,
          );
          final sets = program.setsFor(entries[i].id);
          expect(sets, hasLength(expected.sets));
          for (final set in sets) {
            expect(set.reps, expected.min);
            expect(set.repsMax, expected.max);
            expect(set.holdSeconds, expected.hold);
          }
        }
      }
      expect(await repo.db.select(repo.db.workoutSessions).get(), isEmpty);
      expect(
        program.exercises.every(
          (e) => e.muscleGroups.isNotEmpty && e.equipment.isNotEmpty,
        ),
        isTrue,
      );
    },
  );

  test(
    'Seed reuses existing exercises and keeps existing day assignments',
    () async {
      final repo = repository();
      final exerciseId = await repo.saveExercise(
        name: 'Pull-up',
        muscles: 'Custom muscles',
        equipment: 'Home bar',
        type: 'Calisthenics',
      );
      await repo.assignDay(1, null);
      await repo.seedDefaults();
      final program = await repo.load();
      final matches = program.exercises.where((e) => e.name == 'Pull-up');
      expect(matches, hasLength(1));
      expect(matches.single.id, exerciseId);
      expect(matches.single.equipment, 'Home bar');
      expect(program.templateForDay(1), isNull);
    },
  );

  test(
    'Template, exercise and set CRUD and ordering are persistent and validated',
    () async {
      final repo = repository();
      final first = await repo.saveTemplate(name: 'First');
      final second = await repo.saveTemplate(name: 'Second');
      final exercise = await repo.saveExercise(
        name: 'Custom push',
        muscles: 'Chest',
        equipment: 'Bodyweight',
        type: 'Calisthenics',
      );
      final otherExercise = await repo.saveExercise(
        name: 'Custom pull',
        muscles: 'Back',
        equipment: 'Bar',
        type: 'Calisthenics',
      );
      final entry = await repo.addExercise(first, exercise);
      final otherEntry = await repo.addExercise(first, otherExercise);
      await repo.saveTemplate(
        id: first,
        name: 'Edited first',
        notes: 'Program notes',
      );
      await repo.saveExercise(
        id: exercise,
        name: 'Edited push',
        muscles: 'Chest, Triceps',
        equipment: 'Bench',
        type: 'Calisthenics',
        instructions: 'A note',
      );
      await repo.assignDay(5, first);
      await repo.reorderTemplates([second, first]);
      await repo.reorderExercises(first, [otherEntry, entry]);
      var data = await repo.load();
      final setId = data.setsFor(entry).single.id;
      await repo.saveSet(
        id: setId,
        entryId: entry,
        reps: 6,
        repsMax: 10,
        weightKg: 12.5,
        assistanceKg: 5,
        holdSeconds: 15,
      );
      await repo.saveSet(entryId: entry, reps: 8, repsMax: 12);
      data = await repo.load();
      final setIds = data
          .setsFor(entry)
          .map((s) => s.id)
          .toList()
          .reversed
          .toList();
      await repo.reorderSets(entry, setIds);
      await repo.replaceExercise(otherEntry, exercise);
      data = await repo.load();
      expect(data.templates.map((t) => t.id), [second, first]);
      expect(data.templates.last.name, 'Edited first');
      expect(data.templates.last.notes, 'Program notes');
      expect(data.entriesFor(first).map((e) => e.id), [otherEntry, entry]);
      expect(data.entriesFor(first).first.exerciseId, exercise);
      expect(data.setsFor(entry).map((s) => s.id), setIds);
      expect(data.setsFor(entry).last.weightKg, 12.5);
      expect(data.setsFor(entry).last.assistanceKg, 5);
      expect(data.setsFor(entry).last.holdSeconds, 15);
      expect(data.exerciseFor(exercise).isCustom, isTrue);
      expect(data.templateForDay(5)?.id, first);
      await expectLater(
        repo.reorderExercises(first, [entry, entry]),
        throwsArgumentError,
      );
      await expectLater(repo.reorderSets(entry, [setId]), throwsArgumentError);
      await expectLater(repo.reorderTemplates([second]), throwsArgumentError);
      expect((await repo.load()).templates.map((t) => t.id), [second, first]);
      await expectLater(
        repo.saveSet(entryId: entry, reps: 10, repsMax: 5),
        throwsArgumentError,
      );
      await expectLater(
        repo.saveSet(entryId: entry, weightKg: double.nan),
        throwsArgumentError,
      );
      await expectLater(repo.saveTemplate(name: '  '), throwsArgumentError);
      await expectLater(
        repo.saveExercise(
          name: ' edited PUSH ',
          muscles: 'Chest',
          equipment: 'Bench',
          type: 'Strength',
        ),
        throwsArgumentError,
      );
      await expectLater(repo.assignDay(8, first), throwsArgumentError);
      await expectLater(repo.assignDay(1, 9999), throwsException);
      await expectLater(repo.deleteExercise(exercise), throwsStateError);
      await repo.deleteSet(setId);
      await repo.removeExercise(otherEntry);
      await repo.deleteTemplate(first);
      await repo.deleteExercise(exercise);
      data = await repo.load();
      expect(data.entries, isEmpty);
      expect(data.sets, isEmpty);
      expect(data.templateForDay(5), isNull);
      expect(data.exercises.any((e) => e.id == exercise), isFalse);
    },
  );

  test(
    'Program mutations never overwrite historical session snapshots',
    () async {
      final repo = repository();
      final db = repo.db;
      await repo.seedDefaults();
      final data = await repo.load();
      final template = data.templates.first;
      final exercise = data.exerciseFor(
        data.entriesFor(template.id).first.exerciseId,
      );
      final session = await db
          .into(db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              name: template.name,
              startedAt: DateTime(2026, 1, 1),
              completedAt: Value(DateTime(2026, 1, 1)),
            ),
          );
      final entry = await db
          .into(db.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              sessionId: session,
              exerciseId: Value(exercise.id),
              name: exercise.name,
              category: exercise.category,
              equipment: exercise.equipment,
              position: 0,
            ),
          );
      await db
          .into(db.sessionSets)
          .insert(
            SessionSetsCompanion.insert(
              sessionExerciseId: entry,
              position: 0,
              reps: const Value(9),
              weightKg: const Value(25),
              isCompleted: const Value(true),
            ),
          );
      final beforeSession = await db.select(db.workoutSessions).getSingle();
      final beforeExercise = await db.select(db.sessionExercises).getSingle();
      final beforeSet = await db.select(db.sessionSets).getSingle();
      await repo.saveTemplate(id: template.id, name: 'Different program');
      await repo.saveExercise(
        id: exercise.id,
        name: 'Different exercise',
        muscles: 'Changed',
        equipment: 'Other',
        type: 'Skill',
      );
      await repo.deleteTemplate(template.id);
      expect(await db.select(db.workoutSessions).getSingle(), beforeSession);
      expect(await db.select(db.sessionExercises).getSingle(), beforeExercise);
      expect(await db.select(db.sessionSets).getSingle(), beforeSet);
    },
  );

  test('Live program stream reports persisted edits', () async {
    final repo = repository();
    final changed = repo.watchProgram().firstWhere(
      (p) => p.templates.any((t) => t.name == 'New workout'),
    );
    await repo.saveTemplate(name: 'New workout');
    expect((await changed).templates.single.name, 'New workout');
  });

  test(
    'Reopening preserves edits, rest days and deletions without reseeding',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'forge_program_test_',
      );
      final file = File('${directory.path}/program.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        var repo = ProgramRepository(db);
        await repo.seedDefaults();
        final data = await repo.load();
        final deleted = data.templates.first;
        await repo.deleteTemplate(deleted.id);
        await repo.saveTemplate(id: data.templates.last.id, name: 'My skills');
        await repo.assignDay(2, null);
        final unused = data.exercises.firstWhere(
          (e) => e.name == 'Incline Push-up',
        );
        await repo.deleteExercise(unused.id);
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        repo = ProgramRepository(db);
        await repo.seedDefaults();
        final reopened = await repo.load();
        expect(reopened.templates, hasLength(4));
        expect(reopened.templates.any((t) => t.name == 'My skills'), isTrue);
        expect(reopened.templates.any((t) => t.id == deleted.id), isFalse);
        expect(reopened.templateForDay(1), isNull);
        expect(reopened.templateForDay(2), isNull);
        expect(reopened.exercises.any((e) => e.id == unused.id), isFalse);
        expect(await db.select(db.workoutSessions).get(), isEmpty);
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'Schema v1 upgrades in place without losing programs or history',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'forge_migration_test_',
      );
      final file = File('${directory.path}/migration.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        await db.initialize();
        await db
            .into(db.exercises)
            .insert(ExercisesCompanion.insert(name: 'Existing exercise'));
        await db
            .into(db.workoutTemplates)
            .insert(
              WorkoutTemplatesCompanion.insert(name: 'Existing template'),
            );
        await db
            .into(db.workoutSessions)
            .insert(
              WorkoutSessionsCompanion.insert(
                name: 'Existing history',
                startedAt: DateTime(2026, 1, 1),
              ),
            );
        await removePhase3Columns(db);
        // Remove the Phase 2 columns to reproduce the Phase 1 schema.
        await db.customStatement(
          'ALTER TABLE exercises DROP COLUMN muscle_groups',
        );
        await db.customStatement(
          'ALTER TABLE workout_templates DROP COLUMN position',
        );
        await db.customStatement(
          'ALTER TABLE template_sets DROP COLUMN reps_max',
        );
        await db.customStatement('PRAGMA user_version = 1');
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        await db.initialize();
        expect(
          (await db.select(db.exercises).getSingle()).name,
          'Existing exercise',
        );
        expect(
          (await db.select(db.exercises).getSingle()).muscleGroups,
          'General',
        );
        expect((await db.select(db.workoutTemplates).getSingle()).position, 0);
        expect(
          (await db.select(db.workoutSessions).getSingle()).name,
          'Existing history',
        );
        expect(
          (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
            'user_version',
          ),
          7,
        );
        await ProgramRepository(db).seedDefaults();
        expect(await db.select(db.workoutSessions).get(), hasLength(1));
        expect(
          (await db.customSelect('PRAGMA foreign_key_check').get()),
          isEmpty,
        );
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
