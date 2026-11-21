import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';

void main() {
  AppDatabase memoryDatabase() {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    return database;
  }

  test('Fresh database contains no invented training data', () async {
    final db = memoryDatabase();
    await db.initialize();
    expect(await db.select(db.workoutSessions).get(), isEmpty);
    expect(await db.select(db.exercises).get(), isEmpty);
    expect(await db.select(db.workoutTemplates).get(), isEmpty);
    expect(
      (await db.customSelect('PRAGMA foreign_keys').getSingle()).read<int>(
        'foreign_keys',
      ),
      1,
    );
  });

  test('Template edits and deletion preserve session snapshots', () async {
    final db = memoryDatabase();
    final templateId = await db
        .into(db.workoutTemplates)
        .insert(WorkoutTemplatesCompanion.insert(name: 'Push'));
    final exerciseId = await db
        .into(db.exercises)
        .insert(ExercisesCompanion.insert(name: 'Push-up'));
    final plannedExercise = await db
        .into(db.templateExercises)
        .insert(
          TemplateExercisesCompanion.insert(
            templateId: templateId,
            exerciseId: exerciseId,
            position: 0,
          ),
        );
    await db
        .into(db.templateSets)
        .insert(
          TemplateSetsCompanion.insert(
            templateExerciseId: plannedExercise,
            position: 0,
            reps: const Value(10),
          ),
        );
    await db
        .into(db.scheduleDays)
        .insert(
          ScheduleDaysCompanion.insert(
            weekday: const Value(1),
            templateId: Value(templateId),
          ),
        );
    final sessionId = await db
        .into(db.workoutSessions)
        .insert(
          WorkoutSessionsCompanion.insert(
            name: 'Push',
            startedAt: DateTime(2026, 1, 1),
            completedAt: Value(DateTime(2026, 1, 1)),
          ),
        );
    final loggedExercise = await db
        .into(db.sessionExercises)
        .insert(
          SessionExercisesCompanion.insert(
            sessionId: sessionId,
            exerciseId: Value(exerciseId),
            name: 'Push-up',
            category: 'strength',
            equipment: 'bodyweight',
            position: 0,
          ),
        );
    await db
        .into(db.sessionSets)
        .insert(
          SessionSetsCompanion.insert(
            sessionExerciseId: loggedExercise,
            position: 0,
            reps: const Value(12),
            isCompleted: const Value(true),
          ),
        );

    await (db.update(db.exercises)..where((e) => e.id.equals(exerciseId)))
        .write(const ExercisesCompanion(name: Value('Edited exercise')));
    await (db.delete(
      db.workoutTemplates,
    )..where((t) => t.id.equals(templateId))).go();
    await (db.delete(db.exercises)..where((e) => e.id.equals(exerciseId))).go();

    expect(await db.select(db.templateSets).get(), isEmpty);
    expect((await db.select(db.scheduleDays).getSingle()).templateId, isNull);
    expect((await db.select(db.sessionExercises).getSingle()).name, 'Push-up');
    expect(
      (await db.select(db.sessionExercises).getSingle()).exerciseId,
      isNull,
    );
    expect((await db.select(db.sessionSets).getSingle()).reps, 12);
    expect(await db.watchCompletedSessions().first, hasLength(1));
    await db.delete(db.workoutSessions).go();
    expect(await db.select(db.sessionExercises).get(), isEmpty);
    expect(await db.select(db.sessionSets).get(), isEmpty);
  });

  test(
    'Draft sets and settings survive closing and reopening a file',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'forge_database_test_',
      );
      final file = File('${directory.path}/forge.sqlite');
      var disk = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final sessionId = await disk
            .into(disk.workoutSessions)
            .insert(
              WorkoutSessionsCompanion.insert(
                name: 'Skills',
                startedAt: DateTime(2026, 1, 1),
              ),
            );
        final exerciseId = await disk
            .into(disk.sessionExercises)
            .insert(
              SessionExercisesCompanion.insert(
                sessionId: sessionId,
                name: 'L-sit',
                category: 'calisthenics',
                equipment: 'parallettes',
                position: 0,
              ),
            );
        await disk
            .into(disk.sessionSets)
            .insert(
              SessionSetsCompanion.insert(
                sessionExerciseId: exerciseId,
                position: 0,
                holdSeconds: const Value(15),
                assistanceKg: const Value(5),
              ),
            );
        await disk
            .into(disk.appSettings)
            .insert(
              AppSettingsCompanion.insert(key: 'weightUnit', value: 'kg'),
            );
        await disk.close();
        disk = AppDatabase.forTesting(NativeDatabase(file));
        expect(
          (await disk.select(disk.workoutSessions).getSingle()).completedAt,
          isNull,
        );
        expect(
          (await disk.select(disk.sessionSets).getSingle()).holdSeconds,
          15,
        );
        expect(
          (await disk.select(disk.sessionSets).getSingle()).assistanceKg,
          5,
        );
        expect((await disk.select(disk.appSettings).getSingle()).value, 'kg');
        expect(await disk.watchCompletedSessions().first, isEmpty);
      } finally {
        await disk.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'Foreign keys and nonnegative manual hold durations are enforced',
    () async {
      final db = memoryDatabase();
      await expectLater(
        db
            .into(db.sessionSets)
            .insert(
              SessionSetsCompanion.insert(sessionExerciseId: 999, position: 0),
            ),
        throwsException,
      );
      await expectLater(
        db
            .into(db.scheduleDays)
            .insert(ScheduleDaysCompanion.insert(weekday: const Value(8))),
        throwsException,
      );
      final sessionId = await db
          .into(db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              name: 'Skills',
              startedAt: DateTime(2026, 1, 1),
            ),
          );
      final exerciseId = await db
          .into(db.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              sessionId: sessionId,
              name: 'L-sit',
              category: 'calisthenics',
              equipment: 'bodyweight',
              position: 0,
            ),
          );
      await expectLater(
        db
            .into(db.sessionSets)
            .insert(
              SessionSetsCompanion.insert(
                sessionExerciseId: exerciseId,
                position: 0,
                holdSeconds: const Value(-1),
              ),
            ),
        throwsException,
      );
    },
  );

  test(
    'Schema v3 legacy mastery tables migrate without losing user data',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'forge_mastery_migration_test_',
      );
      final file = File('${directory.path}/forge.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      try {
        await db.initialize();
        await db
            .into(db.workoutSessions)
            .insert(
              WorkoutSessionsCompanion.insert(
                name: 'Preserved workout',
                startedAt: DateTime(2026, 1, 1),
                completedAt: Value(DateTime(2026, 1, 1, 1)),
              ),
            );
        await db
            .into(db.bodyMeasurements)
            .insert(
              BodyMeasurementsCompanion.insert(
                recordedAt: DateTime(2026, 1, 2),
                bodyweightKg: const Value(82.5),
              ),
            );
        await db
            .into(db.appSettings)
            .insert(
              AppSettingsCompanion.insert(key: 'weightUnit', value: 'kg'),
            );

        await db.customStatement('DROP TABLE level_attempts');
        await db.customStatement('DROP TABLE level_progress_records');
        await db.customStatement('DROP TABLE track_metadata_records');
        await db.customStatement('''
          CREATE TABLE level_attempts (
            id TEXT NOT NULL PRIMARY KEY,
            track_id TEXT NOT NULL,
            level_id TEXT NOT NULL,
            level_number INTEGER NOT NULL,
            attempt_number INTEGER NOT NULL,
            version INTEGER NOT NULL,
            started_at INTEGER NOT NULL,
            completed_at INTEGER NOT NULL,
            passed INTEGER NOT NULL,
            failure_reason TEXT,
            snapshot_json TEXT NOT NULL
          )
        ''');
        await db.customStatement('''
          CREATE TABLE level_progress_records (
            track_id TEXT NOT NULL,
            level_id TEXT NOT NULL,
            level_number INTEGER NOT NULL,
            status TEXT NOT NULL,
            attempts_count INTEGER NOT NULL DEFAULT 0,
            passed_at INTEGER,
            last_attempt_at INTEGER,
            best_attempt_id TEXT,
            PRIMARY KEY (track_id, level_id)
          )
        ''');
        await db.customStatement('''
          CREATE TABLE track_metadata_records (
            track_id TEXT NOT NULL PRIMARY KEY,
            track_name TEXT NOT NULL,
            version INTEGER NOT NULL,
            total_levels INTEGER NOT NULL,
            last_synced_at INTEGER NOT NULL
          )
        ''');
        const timestamp = 1767225600;
        await db.customStatement('''
          INSERT INTO level_attempts VALUES (
            'legacy-attempt', 'home_pushups', 'lvl_01', 1, 2, 7,
            $timestamp, $timestamp, 1, NULL, '{}'
          )
        ''');
        await db.customStatement('''
          INSERT INTO level_progress_records VALUES (
            'home_pushups', 'lvl_01', 1, 'passed', 2,
            $timestamp, $timestamp, 'legacy-attempt'
          )
        ''');
        await db.customStatement('''
          INSERT INTO track_metadata_records VALUES (
            'home_pushups', 'Home Push-ups', 7, 80, $timestamp
          )
        ''');
        await db.customStatement(
          'ALTER TABLE session_exercises DROP COLUMN notes',
        );
        await db.customStatement('ALTER TABLE session_sets DROP COLUMN rpe');
        await db.customStatement('ALTER TABLE session_sets DROP COLUMN rir');
        await db.customStatement(
          'ALTER TABLE progress_photos DROP COLUMN image_data',
        );
        await db.customStatement(
          'ALTER TABLE progress_photos DROP COLUMN mime_type',
        );
        await db.customStatement('PRAGMA user_version = 3');
        await db.close();

        db = AppDatabase.forTesting(NativeDatabase(file));
        await db.initialize();

        expect(
          (await db.select(db.workoutSessions).getSingle()).name,
          'Preserved workout',
        );
        expect(
          (await db.select(db.bodyMeasurements).getSingle()).bodyweightKg,
          82.5,
        );
        expect((await db.select(db.appSettings).getSingle()).value, 'kg');
        final progress = await db.select(db.levelProgressRecords).getSingle();
        expect(
          (progress.isUnlocked, progress.isPassed, progress.attemptsCount),
          (true, true, 2),
        );
        expect(progress.bestAttemptId, isNotNull);
        final attempt = await db.select(db.levelAttempts).getSingle();
        expect(
          (attempt.isPassed, attempt.isAbandoned, attempt.levelVersion),
          (true, false, 7),
        );
        final metadata = await db.select(db.trackMetadataRecords).getSingle();
        expect((metadata.trackId, metadata.version), ('home_pushups', 7));
        expect(
          (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
            'user_version',
          ),
          7,
        );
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
