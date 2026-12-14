import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../challenges/data/challenge_repository.dart';
import '../../workout/data/workout_repository.dart';
import '../../workout/data/exercise_swap_catalog.dart';
import '../../../core/database/connection/connection.dart';

class BackupValidationException implements Exception {
  const BackupValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

class BackupSummary {
  const BackupSummary({
    required this.exportedAt,
    required this.schemaVersion,
    required this.rowCount,
  });

  final DateTime exportedAt;
  final int schemaVersion;
  final int rowCount;
}

class BackupService {
  BackupService(this.db);

  final AppDatabase db;

  static const formatName = 'forge-fitness-backup';
  static const formatVersion = 1;

  static const _tables = <String, Set<String>>{
    'exercises': {
      'id',
      'name',
      'category',
      'equipment',
      'instructions',
      'muscle_groups',
      'is_custom',
    },
    'workout_templates': {'id', 'name', 'notes', 'position'},
    'schedule_days': {'weekday', 'template_id'},
    'template_exercises': {'id', 'template_id', 'exercise_id', 'position'},
    'template_sets': {
      'id',
      'template_exercise_id',
      'position',
      'reps',
      'reps_max',
      'weight_kg',
      'assistance_kg',
      'hold_seconds',
    },
    'workout_sessions': {
      'id',
      'name',
      'started_at',
      'completed_at',
      'notes',
      'active_slot',
    },
    'session_exercises': {
      'id',
      'session_id',
      'exercise_id',
      'history_key',
      'mastery_exercise_id',
      'name',
      'category',
      'equipment',
      'notes',
      'position',
    },
    'session_sets': {
      'id',
      'session_exercise_id',
      'position',
      'reps',
      'weight_kg',
      'assistance_kg',
      'hold_seconds',
      'is_completed',
      'rpe',
      'rir',
      'target_reps',
      'target_reps_max',
      'target_weight_kg',
      'target_assistance_kg',
      'target_hold_seconds',
    },
    'body_measurements': {
      'id',
      'recorded_at',
      'bodyweight_kg',
      'chest_cm',
      'waist_cm',
      'hips_cm',
      'arm_cm',
      'thigh_cm',
    },
    'progress_photos': {
      'id',
      'recorded_at',
      'local_path',
      'image_data',
      'mime_type',
      'notes',
    },
    'app_settings': {'key', 'value'},
    'level_attempts': {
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
    },
    'level_progress_records': {
      'track_id',
      'level_id',
      'level_number',
      'is_unlocked',
      'is_passed',
      'unlocked_at',
      'passed_at',
      'attempts_count',
      'best_attempt_id',
      'completion_status',
      'auto_skipped_by_attempt_id',
      'auto_skipped_by_session_id',
      'auto_skip_reason',
    },
    'track_metadata_records': {
      'track_id',
      'version',
      'content_hash',
      'last_imported_at',
    },
    'exercise_baselines': {
      'exercise_id',
      'working_weight_kg',
      'reference_sets',
      'reference_reps',
      'load_type',
      'bar_weight_kg',
      'available_plates_csv',
      'available_dumbbells_csv',
      'machine_increment_kg',
      'configured_at',
      'updated_at',
    },
  };

  Future<Uint8List> exportBackup() async {
    final exportedAt = DateTime.now().toUtc();
    final tables = <String, Object?>{};
    for (final table in _tables.keys) {
      final rows = await db.customSelect('SELECT * FROM $table').get();
      tables[table] = [
        for (final row in rows)
          {
            for (final entry in row.data.entries)
              entry.key: _encodeValue(entry.value),
          },
      ];
    }
    final document = <String, Object?>{
      'format': formatName,
      'formatVersion': formatVersion,
      'schemaVersion': db.schemaVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'tables': tables,
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(document)));
  }

  Future<BackupSummary> validate(Uint8List bytes) async {
    final document = _decodeDocument(bytes);
    final executor = openInMemoryValidationConnection();
    if (executor != null) {
      final validationDb = AppDatabase.forTesting(executor);
      try {
        await validationDb.initialize();
        await _replaceDatabase(validationDb, document.tables);
        final violations = await validationDb
            .customSelect('PRAGMA foreign_key_check')
            .get();
        if (violations.isNotEmpty) {
          throw const BackupValidationException(
            'Backup contains invalid relationships.',
          );
        }
      } on BackupValidationException {
        rethrow;
      } catch (error) {
        throw BackupValidationException('Backup validation failed: $error');
      } finally {
        await validationDb.close();
      }
    }
    return BackupSummary(
      exportedAt: document.exportedAt,
      schemaVersion: document.schemaVersion,
      rowCount: document.tables.values.fold<int>(
        0,
        (sum, rows) => sum + rows.length,
      ),
    );
  }

  Future<void> restore(Uint8List bytes) async {
    final document = _decodeDocument(bytes);
    await validate(bytes);
    await db.transaction(() async {
      await _replaceDatabase(db, document.tables);
      await ChallengeRepository(db).refresh();
      WorkoutRepository.invalidatePrevious(db);
      ExerciseSwapPreferencesService.instance.invalidateCache();
    });
  }

  _BackupDocument _decodeDocument(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const BackupValidationException('Backup file is empty.');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw const BackupValidationException('Backup is not valid UTF-8 JSON.');
    }
    if (decoded is! Map<String, dynamic> || decoded['format'] != formatName) {
      throw const BackupValidationException('This is not a FORGE backup.');
    }
    if (decoded['formatVersion'] != formatVersion) {
      throw const BackupValidationException(
        'Unsupported backup format version.',
      );
    }
    final schemaVersion = decoded['schemaVersion'];
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > db.schemaVersion) {
      throw const BackupValidationException(
        'Backup database version is not supported by this app.',
      );
    }
    final exportedAt = DateTime.tryParse(
      decoded['exportedAt']?.toString() ?? '',
    );
    if (exportedAt == null) {
      throw const BackupValidationException('Backup export date is invalid.');
    }
    final rawTables = decoded['tables'];
    if (rawTables is! Map<String, dynamic>) {
      throw const BackupValidationException('Backup tables are missing.');
    }
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _tables.entries) {
      final rawRows = rawTables[table.key];
      if (rawRows == null &&
          table.key == 'exercise_baselines' &&
          schemaVersion < 7) {
        tables[table.key] = const [];
        continue;
      }
      if (rawRows is! List) {
        throw BackupValidationException(
          'Backup table ${table.key} is missing.',
        );
      }
      final rows = <Map<String, Object?>>[];
      for (final rawRow in rawRows) {
        if (rawRow is! Map<String, dynamic>) {
          throw BackupValidationException('Invalid row in ${table.key}.');
        }
        if (rawRow.keys.any((column) => !table.value.contains(column))) {
          throw BackupValidationException('Unknown column in ${table.key}.');
        }
        rows.add({
          for (final entry in rawRow.entries)
            entry.key: _decodeValue(entry.value),
        });
      }
      tables[table.key] = rows;
    }
    return _BackupDocument(
      exportedAt: exportedAt.toUtc(),
      schemaVersion: schemaVersion,
      tables: tables,
    );
  }

  Future<void> _replaceDatabase(
    AppDatabase target,
    Map<String, List<Map<String, Object?>>> tables,
  ) => target.transaction(() async {
    for (final table in _tables.keys.toList().reversed) {
      await target.customStatement('DELETE FROM $table');
    }
    for (final table in _tables.entries) {
      for (final row in tables[table.key]!) {
        if (row.isEmpty) continue;
        final columns = row.keys.toList(growable: false);
        final placeholders = List.filled(columns.length, '?').join(', ');
        await target.customInsert(
          'INSERT INTO ${table.key} (${columns.join(', ')}) VALUES ($placeholders)',
          variables: [
            for (final column in columns) Variable<Object>(row[column]),
          ],
        );
      }
    }
  });

  static Object? _encodeValue(Object? value) {
    if (value is Uint8List) return {r'$bytes': base64Encode(value)};
    return value;
  }

  static Object? _decodeValue(Object? value) {
    if (value is Map<String, dynamic> &&
        value.length == 1 &&
        value[r'$bytes'] is String) {
      try {
        return Uint8List.fromList(base64Decode(value[r'$bytes'] as String));
      } catch (_) {
        throw const BackupValidationException(
          'Backup contains invalid binary data.',
        );
      }
    }
    if (value == null || value is num || value is String) return value;
    throw const BackupValidationException(
      'Backup contains an unsupported value.',
    );
  }
}

class _BackupDocument {
  const _BackupDocument({
    required this.exportedAt,
    required this.schemaVersion,
    required this.tables,
  });

  final DateTime exportedAt;
  final int schemaVersion;
  final Map<String, List<Map<String, Object?>>> tables;
}
