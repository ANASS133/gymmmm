import 'package:drift/drift.dart';

import 'connection/connection.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Exercises,
    WorkoutTemplates,
    ScheduleDays,
    TemplateExercises,
    TemplateSets,
    WorkoutSessions,
    SessionExercises,
    SessionSets,
    BodyMeasurements,
    ProgressPhotos,
    AppSettings,
    LevelAttempts,
    LevelProgressRecords,
    TrackMetadataRecords,
    ExerciseBaselines,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE UNIQUE INDEX one_active_workout ON workout_sessions (active_slot)',
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(exercises, exercises.muscleGroups);
        await m.addColumn(workoutTemplates, workoutTemplates.position);
        await m.addColumn(templateSets, templateSets.repsMax);
      }
      if (from < 3) {
        await m.addColumn(workoutSessions, workoutSessions.activeSlot);
        await m.addColumn(sessionExercises, sessionExercises.historyKey);
        await m.addColumn(sessionSets, sessionSets.targetReps);
        await m.addColumn(sessionSets, sessionSets.targetRepsMax);
        await m.addColumn(sessionSets, sessionSets.targetWeightKg);
        await m.addColumn(sessionSets, sessionSets.targetAssistanceKg);
        await m.addColumn(sessionSets, sessionSets.targetHoldSeconds);
        await customStatement(
          'UPDATE session_exercises SET history_key = exercise_id',
        );
        // Preserve all legacy drafts; resume the latest first, without fabricating completion.
        await customStatement(
          'UPDATE workout_sessions SET active_slot = 1 WHERE id = '
          '(SELECT id FROM workout_sessions WHERE completed_at IS NULL ORDER BY started_at DESC, id DESC LIMIT 1)',
        );
        await customStatement(
          'CREATE UNIQUE INDEX one_active_workout ON workout_sessions (active_slot)',
        );
      }
      if (from < 4) {
        await _migrateMasteryTablesToV4(m);
      }
      if (from < 5) {
        await _addV5Columns(m);
      }
      if (from < 6) {
        await _addV6Columns(m);
      }
      if (from < 7) {
        await _addV7Tables(m);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Non-destructive lookup indexes also apply to existing installations.
      await customStatement(
        'CREATE INDEX IF NOT EXISTS session_exercise_mastery_identity ON session_exercises (mastery_exercise_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS session_exercise_name_identity ON session_exercises (LOWER(name))',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS session_exercise_history_identity ON session_exercises (history_key)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS session_exercise_library_identity ON session_exercises (exercise_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS session_set_exercise_lookup ON session_sets (session_exercise_id)',
      );
    },
  );

  Future<Set<String>> _tableColumns(String tableName) async {
    final rows = await customSelect('PRAGMA table_info($tableName)').get();
    return rows.map((row) => row.read<String>('name')).toSet();
  }

  Future<void> _addV5Columns(Migrator m) async {
    final exerciseColumns = await _tableColumns('session_exercises');
    if (!exerciseColumns.contains('notes')) {
      await m.addColumn(sessionExercises, sessionExercises.notes);
    }
    final setColumns = await _tableColumns('session_sets');
    if (!setColumns.contains('rpe')) {
      await m.addColumn(sessionSets, sessionSets.rpe);
    }
    if (!setColumns.contains('rir')) {
      await m.addColumn(sessionSets, sessionSets.rir);
    }
    final photoColumns = await _tableColumns('progress_photos');
    if (!photoColumns.contains('image_data')) {
      await m.addColumn(progressPhotos, progressPhotos.imageData);
    }
    if (!photoColumns.contains('mime_type')) {
      await m.addColumn(progressPhotos, progressPhotos.mimeType);
    }
  }

  Future<void> _addV6Columns(Migrator m) async {
    final sessionExColumns = await _tableColumns('session_exercises');
    if (!sessionExColumns.contains('mastery_exercise_id')) {
      await m.addColumn(sessionExercises, sessionExercises.masteryExerciseId);
    }
    final progressColumns = await _tableColumns('level_progress_records');
    if (!progressColumns.contains('completion_status')) {
      await m.addColumn(
        levelProgressRecords,
        levelProgressRecords.completionStatus,
      );
      await customStatement('''
        UPDATE level_progress_records
        SET completion_status = CASE
          WHEN is_passed = 1 THEN 'completed'
          WHEN is_unlocked = 1 THEN 'available'
          ELSE 'locked'
        END
      ''');
    }
    if (!progressColumns.contains('auto_skipped_by_attempt_id')) {
      await m.addColumn(
        levelProgressRecords,
        levelProgressRecords.autoSkippedByAttemptId,
      );
    }
    if (!progressColumns.contains('auto_skipped_by_session_id')) {
      await m.addColumn(
        levelProgressRecords,
        levelProgressRecords.autoSkippedBySessionId,
      );
    }
    if (!progressColumns.contains('auto_skip_reason')) {
      await m.addColumn(
        levelProgressRecords,
        levelProgressRecords.autoSkipReason,
      );
    }
  }

  Future<void> _addV7Tables(Migrator m) async {
    final baselineColumns = await _tableColumns('exercise_baselines');
    if (baselineColumns.isEmpty) {
      await m.createTable(exerciseBaselines);
    }
  }

  Future<void> _migrateMasteryTablesToV4(Migrator m) async {
    await _migrateLevelAttempts(m);
    await _migrateLevelProgress(m);
    await _migrateTrackMetadata(m);
    await customStatement('''
      UPDATE level_progress_records
      SET best_attempt_id = (
        SELECT id FROM level_attempts
        WHERE level_attempts.track_id = level_progress_records.track_id
          AND level_attempts.level_id = level_progress_records.level_id
          AND level_attempts.is_passed = 1
        ORDER BY completed_at DESC, id DESC
        LIMIT 1
      )
      WHERE is_passed = 1 AND best_attempt_id IS NULL
    ''');
  }

  Future<void> _migrateLevelAttempts(Migrator m) async {
    final columns = await _tableColumns('level_attempts');
    if (columns.isEmpty) {
      await m.createTable(levelAttempts);
      return;
    }
    const current = {
      'id',
      'track_id',
      'level_id',
      'level_number',
      'level_version',
      'session_id',
      'started_at',
      'completed_at',
      'is_passed',
      'is_abandoned',
      'evaluation_notes',
    };
    if (columns.containsAll(current)) return;
    const legacy = {
      'id',
      'track_id',
      'level_id',
      'level_number',
      'version',
      'started_at',
      'completed_at',
      'passed',
      'failure_reason',
    };
    if (!columns.containsAll(legacy)) {
      throw StateError(
        'Unsupported level_attempts schema; migration stopped without deleting data.',
      );
    }
    await customStatement(
      'ALTER TABLE level_attempts RENAME TO level_attempts_legacy_v3',
    );
    await m.createTable(levelAttempts);
    await customStatement('''
      INSERT INTO level_attempts (
        track_id, level_id, level_number, level_version, session_id,
        started_at, completed_at, is_passed, is_abandoned, evaluation_notes
      )
      SELECT track_id, level_id, level_number, version, NULL,
        started_at, completed_at, passed, 0, COALESCE(failure_reason, '')
      FROM level_attempts_legacy_v3
      ORDER BY started_at, rowid
    ''');
    await customStatement('DROP TABLE level_attempts_legacy_v3');
  }

  Future<void> _migrateLevelProgress(Migrator m) async {
    final columns = await _tableColumns('level_progress_records');
    if (columns.isEmpty) {
      await m.createTable(levelProgressRecords);
      return;
    }
    const current = {
      'track_id',
      'level_id',
      'level_number',
      'is_unlocked',
      'is_passed',
      'unlocked_at',
      'passed_at',
      'attempts_count',
      'best_attempt_id',
    };
    if (columns.containsAll(current)) return;
    const legacy = {
      'track_id',
      'level_id',
      'level_number',
      'status',
      'attempts_count',
      'passed_at',
    };
    if (!columns.containsAll(legacy)) {
      throw StateError(
        'Unsupported level_progress_records schema; migration stopped without deleting data.',
      );
    }
    await customStatement(
      'ALTER TABLE level_progress_records RENAME TO level_progress_records_legacy_v3',
    );
    await m.createTable(levelProgressRecords);
    await customStatement('''
      INSERT INTO level_progress_records (
        track_id, level_id, level_number, is_unlocked, is_passed,
        unlocked_at, passed_at, attempts_count, best_attempt_id
      )
      SELECT track_id, level_id, level_number,
        CASE WHEN LOWER(status) IN ('unlocked', 'passed', 'complete', 'completed') THEN 1 ELSE 0 END,
        CASE WHEN LOWER(status) IN ('passed', 'complete', 'completed') THEN 1 ELSE 0 END,
        CASE WHEN LOWER(status) IN ('unlocked', 'passed', 'complete', 'completed')
          THEN COALESCE(passed_at, last_attempt_at) ELSE NULL END,
        passed_at, attempts_count, NULL
      FROM level_progress_records_legacy_v3
    ''');
    await customStatement('DROP TABLE level_progress_records_legacy_v3');
  }

  Future<void> _migrateTrackMetadata(Migrator m) async {
    final columns = await _tableColumns('track_metadata_records');
    if (columns.isEmpty) {
      await m.createTable(trackMetadataRecords);
      return;
    }
    const current = {'track_id', 'version', 'content_hash', 'last_imported_at'};
    if (columns.containsAll(current)) return;
    const legacy = {'track_id', 'version', 'last_synced_at'};
    if (!columns.containsAll(legacy)) {
      throw StateError(
        'Unsupported track_metadata_records schema; migration stopped without deleting data.',
      );
    }
    await customStatement(
      'ALTER TABLE track_metadata_records RENAME TO track_metadata_records_legacy_v3',
    );
    await m.createTable(trackMetadataRecords);
    await customStatement('''
      INSERT INTO track_metadata_records (
        track_id, version, content_hash, last_imported_at
      )
      SELECT track_id, version, '', last_synced_at
      FROM track_metadata_records_legacy_v3
    ''');
    await customStatement('DROP TABLE track_metadata_records_legacy_v3');
  }

  Future<void> initialize() async {
    await customSelect('SELECT 1').get();
  }

  Stream<List<WorkoutSession>> watchCompletedSessions() =>
      (select(workoutSessions)
            ..where((s) => s.completedAt.isNotNull())
            ..orderBy([(s) => OrderingTerm.desc(s.completedAt)]))
          .watch();
}
