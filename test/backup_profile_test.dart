import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/profile/data/backup_service.dart';
import 'package:forge_fitness/features/profile/data/profile_repository.dart';

void main() {
  AppDatabase memoryDatabase() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  test('Versioned backup restores all user data and binary photos', () async {
    final source = memoryDatabase();
    await source.initialize();
    final exerciseId = await source
        .into(source.exercises)
        .insert(
          ExercisesCompanion.insert(
            name: 'Preserved press',
            isCustom: const Value(true),
          ),
        );
    final templateId = await source
        .into(source.workoutTemplates)
        .insert(WorkoutTemplatesCompanion.insert(name: 'Preserved program'));
    final templateExerciseId = await source
        .into(source.templateExercises)
        .insert(
          TemplateExercisesCompanion.insert(
            templateId: templateId,
            exerciseId: exerciseId,
            position: 0,
          ),
        );
    await source
        .into(source.templateSets)
        .insert(
          TemplateSetsCompanion.insert(
            templateExerciseId: templateExerciseId,
            position: 0,
            reps: const Value(8),
          ),
        );
    await source
        .into(source.scheduleDays)
        .insert(
          ScheduleDaysCompanion.insert(
            weekday: const Value(1),
            templateId: Value(templateId),
          ),
        );
    final sessionId = await source
        .into(source.workoutSessions)
        .insert(
          WorkoutSessionsCompanion.insert(
            name: 'Preserved history',
            startedAt: DateTime(2026, 1, 1),
            completedAt: Value(DateTime(2026, 1, 1, 1)),
          ),
        );
    final sessionExerciseId = await source
        .into(source.sessionExercises)
        .insert(
          SessionExercisesCompanion.insert(
            sessionId: sessionId,
            exerciseId: Value(exerciseId),
            historyKey: Value(exerciseId),
            name: 'Preserved press',
            category: 'Strength',
            equipment: 'Dumbbells',
            notes: const Value('Keep elbows steady'),
            position: 0,
          ),
        );
    await source
        .into(source.sessionSets)
        .insert(
          SessionSetsCompanion.insert(
            sessionExerciseId: sessionExerciseId,
            position: 0,
            reps: const Value(8),
            weightKg: const Value(22.5),
            rpe: const Value(8.5),
            rir: const Value(1.5),
            isCompleted: const Value(true),
          ),
        );
    final profile = ProfileRepository(source);
    await profile.saveMeasurement(
      recordedAt: DateTime(2026, 1, 2),
      bodyweightKg: 82.5,
      waistCm: 84,
    );
    await profile.addPhoto(
      recordedAt: DateTime(2026, 1, 3),
      fileName: 'progress.png',
      bytes: Uint8List.fromList([1, 2, 3, 4]),
      mimeType: 'image/png',
      notes: 'Front',
    );
    await profile.saveSetting('weightUnit', 'lb');
    await source
        .into(source.levelProgressRecords)
        .insert(
          LevelProgressRecordsCompanion.insert(
            trackId: 'home_pushups',
            levelId: 'home_pushups_L001',
            levelNumber: 1,
            isUnlocked: const Value(true),
            isPassed: const Value(true),
            attemptsCount: const Value(1),
          ),
        );
    await source
        .into(source.trackMetadataRecords)
        .insert(
          TrackMetadataRecordsCompanion.insert(
            trackId: 'home_pushups',
            version: const Value(1),
            lastImportedAt: DateTime(2026, 1, 1),
          ),
        );

    final bytes = await BackupService(source).exportBackup();
    final summary = await BackupService(source).validate(bytes);
    expect(summary.schemaVersion, 7);
    expect(summary.rowCount, greaterThan(10));

    final target = memoryDatabase();
    await target.initialize();
    await target
        .into(target.appSettings)
        .insert(AppSettingsCompanion.insert(key: 'old', value: 'remove me'));
    await BackupService(target).restore(bytes);

    expect(
      (await target.select(target.workoutSessions).getSingle()).name,
      'Preserved history',
    );
    expect(
      (await target.select(target.sessionExercises).getSingle()).notes,
      'Keep elbows steady',
    );
    final restoredSet = await target.select(target.sessionSets).getSingle();
    expect((restoredSet.rpe, restoredSet.rir), (8.5, 1.5));
    expect(
      (await target.select(target.bodyMeasurements).getSingle()).bodyweightKg,
      82.5,
    );
    expect((await target.select(target.progressPhotos).getSingle()).imageData, [
      1,
      2,
      3,
      4,
    ]);
    expect(
      (await target.select(target.appSettings).getSingle()).key,
      'weightUnit',
    );
    expect(
      (await target.select(target.levelProgressRecords).getSingle()).isPassed,
      isTrue,
    );
    expect(
      await target.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test(
    'Invalid or duplicate backup is rejected before current data changes',
    () async {
      final db = memoryDatabase();
      await db.initialize();
      await db
          .into(db.appSettings)
          .insert(AppSettingsCompanion.insert(key: 'keep', value: 'safe'));
      final service = BackupService(db);

      await expectLater(
        service.restore(Uint8List.fromList(utf8.encode('not json'))),
        throwsA(isA<BackupValidationException>()),
      );
      expect((await db.select(db.appSettings).getSingle()).value, 'safe');

      final valid = await service.exportBackup();
      final document = jsonDecode(utf8.decode(valid)) as Map<String, dynamic>;
      final tables = document['tables'] as Map<String, dynamic>;
      final settings = tables['app_settings'] as List<dynamic>;
      settings.add(Map<String, dynamic>.from(settings.single as Map));
      final duplicate = Uint8List.fromList(utf8.encode(jsonEncode(document)));

      await expectLater(
        service.restore(duplicate),
        throwsA(isA<BackupValidationException>()),
      );
      expect((await db.select(db.appSettings).getSingle()).value, 'safe');
    },
  );

  test(
    'Profile settings, measurements and photos are persistent streams',
    () async {
      final db = memoryDatabase();
      await db.initialize();
      final repository = ProfileRepository(db);
      await repository.saveSetting('weightUnit', 'lb');
      await repository.saveSetting('theme', 'black');
      await repository.saveMeasurement(
        recordedAt: DateTime(2026, 2, 1),
        bodyweightKg: 80,
      );
      await repository.addPhoto(
        recordedAt: DateTime(2026, 2, 2),
        fileName: 'photo.jpg',
        bytes: Uint8List.fromList([5, 6]),
        mimeType: 'image/jpeg',
      );

      final settings = await repository.watchSettings().first;
      expect(settings.weightUnit, WeightUnit.pounds);
      expect(settings.theme, ForgeThemePreference.black);

      await repository.saveSetting('theme', 'light');
      final lightSettings = await repository.watchSettings().first;
      expect(lightSettings.theme, ForgeThemePreference.light);
      expect(await repository.watchMeasurements().first, hasLength(1));
      expect((await repository.watchPhotos().first).single.imageData, [5, 6]);
    },
  );
}
