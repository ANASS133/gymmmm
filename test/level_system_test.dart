import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/levels/data/level_evaluator.dart';
import 'package:forge_fitness/features/levels/data/level_json_parser.dart';
import 'package:forge_fitness/features/levels/data/level_loader.dart';
import 'package:forge_fitness/features/levels/data/level_models.dart';
import 'package:forge_fitness/features/levels/data/level_repository.dart';

void main() {
  const sampleTrackJson = '''
{
  "schemaVersion": 1,
  "trackId": "home_pushups",
  "trackName": "Push-up Mastery",
  "category": "home",
  "version": 1,
  "sections": [
    {
      "id": "sec_01",
      "title": "Beginner 1",
      "subtitle": "Base conditioning",
      "order": 1,
      "levelStart": 1,
      "levelEnd": 2
    }
  ],
  "levels": [
    {
      "id": "lvl_01",
      "number": 1,
      "sectionId": "sec_01",
      "title": "Wall Push-ups Level 1",
      "description": "Establish proper scapular control.",
      "exercises": [
        {
          "id": "ex_01",
          "name": "Wall Push-ups",
          "sets": 3,
          "targetReps": 10,
          "targetWeightKg": null,
          "targetAssistanceKg": null,
          "targetHoldSeconds": null,
          "perSide": false,
          "category": "Calisthenics",
          "equipment": "Wall",
          "notes": "Tempo 2-0-2"
        }
      ]
    },
    {
      "id": "lvl_02",
      "number": 2,
      "sectionId": "sec_01",
      "title": "Incline Push-ups Level 2",
      "description": "Progress to an elevated surface.",
      "exercises": [
        {
          "id": "ex_02",
          "name": "Incline Push-ups",
          "sets": 3,
          "targetReps": 12,
          "targetWeightKg": null,
          "targetAssistanceKg": null,
          "targetHoldSeconds": null,
          "perSide": false,
          "category": "Calisthenics",
          "equipment": "Bench",
          "notes": "Full depth"
        }
      ]
    }
  ]
}
''';

  group('JSON Parsing & Validation', () {
    test('Parses valid track definition correctly', () {
      final track = LevelJsonParser.parse(sampleTrackJson);
      expect(track.trackId, 'home_pushups');
      expect(track.trackName, 'Push-up Mastery');
      expect(track.category, 'home');
      expect(track.version, 1);
      expect(track.sections, hasLength(1));
      expect(track.levels, hasLength(2));

      final lvl1 = track.getLevelByNumber(1)!;
      expect(lvl1.title, 'Wall Push-ups Level 1');
      expect(lvl1.exercises, hasLength(1));
      expect(lvl1.exercises.first.sets, 3);
      expect(lvl1.exercises.first.targetReps, 10);
    });

    test('Throws on missing JSON or invalid root', () {
      expect(
        () => LevelJsonParser.parse('not a json'),
        throwsA(isA<LevelValidationException>()),
      );
      expect(
        () => LevelJsonParser.parse('[]'),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('Throws on invalid trackId or mismatching category', () {
      final badTrack = jsonDecode(sampleTrackJson) as Map<String, dynamic>;
      badTrack['trackId'] = 'invalid_track';
      expect(
        () => LevelJsonParser.parse(jsonEncode(badTrack)),
        throwsA(isA<LevelValidationException>()),
      );

      final mismatchCategory =
          jsonDecode(sampleTrackJson) as Map<String, dynamic>;
      mismatchCategory['category'] = 'gym'; // home_pushups must be 'home'
      expect(
        () => LevelJsonParser.parse(jsonEncode(mismatchCategory)),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('Throws on duplicate section IDs or level IDs', () {
      final dupSection = jsonDecode(sampleTrackJson) as Map<String, dynamic>;
      dupSection['sections'] = [
        {
          'id': 'sec_01',
          'title': 'A',
          'order': 1,
          'levelStart': 1,
          'levelEnd': 1,
        },
        {
          'id': 'sec_01',
          'title': 'B',
          'order': 2,
          'levelStart': 2,
          'levelEnd': 2,
        },
      ];
      expect(
        () => LevelJsonParser.parse(jsonEncode(dupSection)),
        throwsA(isA<LevelValidationException>()),
      );

      final dupLevel = jsonDecode(sampleTrackJson) as Map<String, dynamic>;
      dupLevel['levels'][1]['id'] = 'lvl_01'; // Duplicate with level 0
      expect(
        () => LevelJsonParser.parse(jsonEncode(dupLevel)),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('Throws on non-sequential level numbers', () {
      final nonSeq = jsonDecode(sampleTrackJson) as Map<String, dynamic>;
      nonSeq['levels'][1]['number'] = 3; // Skips number 2
      expect(
        () => LevelJsonParser.parse(jsonEncode(nonSeq)),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('Throws on exercise with no reps and no hold duration', () {
      final noTargets = jsonDecode(sampleTrackJson) as Map<String, dynamic>;
      noTargets['levels'][0]['exercises'][0]['targetReps'] = null;
      noTargets['levels'][0]['exercises'][0]['targetHoldSeconds'] = null;
      expect(
        () => LevelJsonParser.parse(jsonEncode(noTargets)),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('Validates complete 80 levels requirement when enabled', () {
      expect(
        () => LevelJsonParser.parse(sampleTrackJson, requireComplete: true),
        throwsA(isA<LevelValidationException>()),
      );
    });
  });

  group('Missing Asset Files', () {
    test('Non-existent track returns TrackNotConfigured state', () async {
      final result = await LevelAssetLoader.loadTrack('gym_legs');
      expect(result, isA<TrackNotConfigured>());
      expect((result as TrackNotConfigured).trackId, 'gym_legs');
    });
  });

  group('Level Evaluation Logic', () {
    final track = LevelJsonParser.parse(sampleTrackJson);
    final level1 = track.getLevelByNumber(1)!;

    test('Fails if session was abandoned or unfinished', () {
      final resAbandoned = LevelEvaluator.evaluate(
        level: level1,
        exercises: [],
        sets: [],
        isFinished: true,
        isAbandoned: true,
      );
      expect(resAbandoned.isPassed, isFalse);

      final resUnfinished = LevelEvaluator.evaluate(
        level: level1,
        exercises: [],
        sets: [],
        isFinished: false,
        isAbandoned: false,
      );
      expect(resUnfinished.isPassed, isFalse);
    });

    test('Fails if exercise is missing or sets are incomplete', () {
      const sessionEx = SessionExercise(
        id: 1,
        sessionId: 10,
        name: 'Wall Push-ups',
        category: 'Calisthenics',
        equipment: 'Wall',
        notes: '',
        position: 0,
      );

      // Only 2 of 3 required sets completed
      const sets = [
        SessionSet(
          id: 1,
          sessionExerciseId: 1,
          position: 0,
          reps: 10,
          isCompleted: true,
        ),
        SessionSet(
          id: 2,
          sessionExerciseId: 1,
          position: 1,
          reps: 10,
          isCompleted: true,
        ),
        SessionSet(
          id: 3,
          sessionExerciseId: 1,
          position: 2,
          reps: 10,
          isCompleted: false,
        ),
      ];

      final res = LevelEvaluator.evaluate(
        level: level1,
        exercises: const [sessionEx],
        sets: sets,
        isFinished: true,
        isAbandoned: false,
      );

      expect(res.isPassed, isFalse);
      expect(res.failureReason, contains('completed 2 of 3 required sets'));
    });

    test('Fails if reps fall below target in any set', () {
      const sessionEx = SessionExercise(
        id: 1,
        sessionId: 10,
        name: 'Wall Push-ups',
        category: 'Calisthenics',
        equipment: 'Wall',
        notes: '',
        position: 0,
      );

      // Set 3 has 8 reps instead of 10
      const sets = [
        SessionSet(
          id: 1,
          sessionExerciseId: 1,
          position: 0,
          reps: 10,
          isCompleted: true,
        ),
        SessionSet(
          id: 2,
          sessionExerciseId: 1,
          position: 1,
          reps: 10,
          isCompleted: true,
        ),
        SessionSet(
          id: 3,
          sessionExerciseId: 1,
          position: 2,
          reps: 8,
          isCompleted: true,
        ),
      ];

      final res = LevelEvaluator.evaluate(
        level: level1,
        exercises: const [sessionEx],
        sets: sets,
        isFinished: true,
        isAbandoned: false,
      );

      expect(res.isPassed, isFalse);
      expect(res.failureReason, contains('8/10 reps'));
    });

    test('Passes when all sets meet or exceed targets in same attempt', () {
      const sessionEx = SessionExercise(
        id: 1,
        sessionId: 10,
        name: 'Wall Push-ups',
        category: 'Calisthenics',
        equipment: 'Wall',
        notes: '',
        position: 0,
      );

      const sets = [
        SessionSet(
          id: 1,
          sessionExerciseId: 1,
          position: 0,
          reps: 10,
          isCompleted: true,
        ),
        SessionSet(
          id: 2,
          sessionExerciseId: 1,
          position: 1,
          reps: 12,
          isCompleted: true,
        ),
        SessionSet(
          id: 3,
          sessionExerciseId: 1,
          position: 2,
          reps: 15,
          isCompleted: true,
        ),
      ];

      final res = LevelEvaluator.evaluate(
        level: level1,
        exercises: const [sessionEx],
        sets: sets,
        isFinished: true,
        isAbandoned: false,
      );

      expect(res.isPassed, isTrue);
      expect(res.failureReason, isNull);
    });

    test('Baseline-loaded exercises require a recorded positive weight', () {
      const loadedLevel = LevelDefinition(
        id: 'loaded',
        number: 1,
        sectionId: 'section',
        title: 'Loaded level',
        exercises: [
          ExerciseTargetDefinition(
            id: 'press',
            name: 'Dumbbell Press',
            sets: 1,
            targetReps: 8,
            loadDescription: '100% baseline per hand',
          ),
        ],
      );
      const exercise = SessionExercise(
        id: 1,
        sessionId: 1,
        name: 'Dumbbell Press',
        category: 'Strength',
        equipment: 'Dumbbells',
        notes: '',
        position: 0,
      );
      const missingWeight = SessionSet(
        id: 1,
        sessionExerciseId: 1,
        position: 0,
        reps: 8,
        isCompleted: true,
      );
      const recordedWeight = SessionSet(
        id: 1,
        sessionExerciseId: 1,
        position: 0,
        reps: 8,
        weightKg: 20,
        isCompleted: true,
      );

      expect(
        LevelEvaluator.evaluate(
          level: loadedLevel,
          exercises: const [exercise],
          sets: const [missingWeight],
          isFinished: true,
          isAbandoned: false,
        ).isPassed,
        isFalse,
      );
      expect(
        LevelEvaluator.evaluate(
          level: loadedLevel,
          exercises: const [exercise],
          sets: const [recordedWeight],
          isFinished: true,
          isAbandoned: false,
        ).isPassed,
        isTrue,
      );
    });
  });

  group('Repository, Sequential Unlocking & Persistence', () {
    late AppDatabase db;
    late LevelRepository repo;
    final track = LevelJsonParser.parse(sampleTrackJson);

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.initialize();
      repo = LevelRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'syncTrack initializes Level 1 as unlocked and Level 2 as locked',
      () async {
        await repo.syncTrack(track);

        final p1 = await repo.getProgress('home_pushups', 'lvl_01');
        final p2 = await repo.getProgress('home_pushups', 'lvl_02');

        expect(p1, isNotNull);
        expect(p1!.isUnlocked, isTrue);
        expect(p1.isPassed, isFalse);

        expect(p2, isNotNull);
        expect(p2!.isUnlocked, isFalse);
        expect(p2.isPassed, isFalse);
      },
    );

    test(
      'Failed attempt does not unlock Level 2 and records attempt history',
      () async {
        await repo.syncTrack(track);
        final level1 = track.getLevelByNumber(1)!;

        final sessionId = await repo.startLevelSession(
          track: track,
          level: level1,
        );

        // Leave set 3 incomplete -> attempt fails
        final eval = await repo.finalizeLevelAttempt(
          track: track,
          level: level1,
          sessionId: sessionId,
          isAbandoned: false,
        );

        expect(eval.isPassed, isFalse);

        // Check level progress
        final p1 = await repo.getProgress('home_pushups', 'lvl_01');
        final p2 = await repo.getProgress('home_pushups', 'lvl_02');

        expect(p1!.isPassed, isFalse);
        expect(p1.attemptsCount, 1);
        expect(p2!.isUnlocked, isFalse); // Level 2 stays locked!

        // Check attempt history
        final attempts = await repo.getAttemptsForLevel('home_pushups', 1);
        expect(attempts, hasLength(1));
        expect(attempts.first.isPassed, isFalse);
      },
    );

    test('Successful attempt unlocks Level 2 sequentially', () async {
      await repo.syncTrack(track);
      final level1 = track.getLevelByNumber(1)!;

      final sessionId = await repo.startLevelSession(
        track: track,
        level: level1,
      );

      // Complete all sets with >= 10 reps
      final sets = await (db.select(db.sessionSets)).get();
      for (final s in sets) {
        await (db.update(
          db.sessionSets,
        )..where((t) => t.id.equals(s.id))).write(
          const SessionSetsCompanion(isCompleted: Value(true), reps: Value(10)),
        );
      }

      // Mark session finished
      await (db.update(db.workoutSessions)
            ..where((s) => s.id.equals(sessionId)))
          .write(WorkoutSessionsCompanion(completedAt: Value(DateTime.now())));

      final eval = await repo.finalizeLevelAttempt(
        track: track,
        level: level1,
        sessionId: sessionId,
        isAbandoned: false,
      );

      expect(eval.isPassed, isTrue);

      final p1 = await repo.getProgress('home_pushups', 'lvl_01');
      final p2 = await repo.getProgress('home_pushups', 'lvl_02');

      expect(p1!.isPassed, isTrue);
      expect(p2!.isUnlocked, isTrue); // UNLOCKED!
      expect(p2.isPassed, isFalse);

      await repo.finalizeLevelAttempt(
        track: track,
        level: level1,
        sessionId: sessionId,
        isAbandoned: false,
      );
      expect(await repo.getAttemptsForLevel('home_pushups', 1), hasLength(1));
      expect(
        (await repo.getProgress('home_pushups', 'lvl_01'))!.attemptsCount,
        1,
      );
    });

    test('Unrelated active workout cannot become a mastery attempt', () async {
      await repo.syncTrack(track);
      await db
          .into(db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              name: 'Regular workout',
              startedAt: DateTime(2026, 1, 1),
              activeSlot: const Value(1),
            ),
          );

      await expectLater(
        repo.startLevelSession(track: track, level: track.getLevelByNumber(1)!),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'Abandoned level saves one failed attempt without a session FK',
      () async {
        await repo.syncTrack(track);
        final result = await repo.finalizeLevelAttempt(
          track: track,
          level: track.getLevelByNumber(1)!,
          sessionId: 999,
          isAbandoned: true,
        );

        expect(result.isPassed, isFalse);
        final attempt = (await repo.getAttemptsForLevel(
          'home_pushups',
          1,
        )).single;
        expect(attempt.isAbandoned, isTrue);
        expect(attempt.sessionId, isNull);
        expect(
          (await repo.getProgress('home_pushups', 'lvl_01'))!.attemptsCount,
          1,
        );
      },
    );

    test('State persists across new repository instances', () async {
      await repo.syncTrack(track);
      final level1 = track.getLevelByNumber(1)!;

      final sessionId = await repo.startLevelSession(
        track: track,
        level: level1,
      );
      final sets = await (db.select(db.sessionSets)).get();
      for (final s in sets) {
        await (db.update(
          db.sessionSets,
        )..where((t) => t.id.equals(s.id))).write(
          const SessionSetsCompanion(isCompleted: Value(true), reps: Value(12)),
        );
      }
      await (db.update(db.workoutSessions)
            ..where((s) => s.id.equals(sessionId)))
          .write(WorkoutSessionsCompanion(completedAt: Value(DateTime.now())));

      await repo.finalizeLevelAttempt(
        track: track,
        level: level1,
        sessionId: sessionId,
        isAbandoned: false,
      );

      // Create a brand new repository instance pointing to the same database
      final repo2 = LevelRepository(db);
      final p2 = await repo2.getProgress('home_pushups', 'lvl_02');

      expect(p2!.isUnlocked, isTrue);
    });

    test('Track progress is independent across tracks', () async {
      await repo.syncTrack(track);

      const pullupJson = '''
{
  "schemaVersion": 1,
  "trackId": "home_pullups",
  "trackName": "Pull-up Mastery",
  "category": "home",
  "version": 1,
  "sections": [
    {"id": "p_sec", "title": "Foundation", "order": 1, "levelStart": 1, "levelEnd": 1}
  ],
  "levels": [
    {
      "id": "p_lvl_01",
      "number": 1,
      "sectionId": "p_sec",
      "title": "Dead Hang Intro",
      "exercises": [
        {"id": "p_ex_01", "name": "Dead Hang", "sets": 1, "targetHoldSeconds": 30}
      ]
    }
  ]
}
''';
      final pullupTrack = LevelJsonParser.parse(pullupJson);
      await repo.syncTrack(pullupTrack);

      final push1 = await repo.getProgress('home_pushups', 'lvl_01');
      final pull1 = await repo.getProgress('home_pullups', 'p_lvl_01');

      expect(push1!.isUnlocked, isTrue);
      expect(pull1!.isUnlocked, isTrue);
      expect(pull1.isPassed, isFalse);
    });

    test('JSON version update preserves existing progress', () async {
      await repo.syncTrack(track);
      final level1 = track.getLevelByNumber(1)!;

      final sessionId = await repo.startLevelSession(
        track: track,
        level: level1,
      );
      final sets = await (db.select(db.sessionSets)).get();
      for (final s in sets) {
        await (db.update(
          db.sessionSets,
        )..where((t) => t.id.equals(s.id))).write(
          const SessionSetsCompanion(isCompleted: Value(true), reps: Value(10)),
        );
      }
      await (db.update(db.workoutSessions)
            ..where((s) => s.id.equals(sessionId)))
          .write(WorkoutSessionsCompanion(completedAt: Value(DateTime.now())));

      await repo.finalizeLevelAttempt(
        track: track,
        level: level1,
        sessionId: sessionId,
        isAbandoned: false,
      );

      // Now update track version to 2
      final updatedJson = sampleTrackJson.replaceFirst(
        '"version": 1',
        '"version": 2',
      );
      final updatedTrack = LevelJsonParser.parse(updatedJson);

      await repo.syncTrack(updatedTrack);

      final p1 = await repo.getProgress('home_pushups', 'lvl_01');
      final p2 = await repo.getProgress('home_pushups', 'lvl_02');

      // User's passed status and unlocked Level 2 are preserved
      expect(p1!.isPassed, isTrue);
      expect(p2!.isUnlocked, isTrue);
    });
  });

  group('Installed Real Level JSON Tracks Validation', () {
    const trackIds = [
      'home_pushups',
      'home_pullups',
      'gym_legs',
      'gym_push',
      'gym_pull',
    ];

    for (final trackId in trackIds) {
      test(
        'Track "$trackId" exists, contains exactly 80 levels and syncs',
        () async {
          final file = File(LevelAssetLoader.assetPathForTrack(trackId));
          expect(
            file.existsSync(),
            isTrue,
            reason: 'File $trackId.json must exist in forge_levels_v4',
          );

          final jsonString = file.readAsStringSync();
          final track = LevelJsonParser.parse(
            jsonString,
            requireComplete: true,
          );

          expect(track.trackId, trackId);
          expect(track.version, 3);
          expect(track.levels.length, 80);
          expect(track.sections.isNotEmpty, isTrue);

          // Verify sequential level numbering
          for (int i = 0; i < 80; i++) {
            expect(track.levels[i].number, i + 1);
          }

          // Verify sync into db
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          final repo = LevelRepository(db);
          await repo.syncTrack(track);

          final p1 = await repo.getProgress(trackId, track.levels[0].id);
          final p2 = await repo.getProgress(trackId, track.levels[1].id);

          expect(p1!.isUnlocked, isTrue);
          expect(p1.isPassed, isFalse);
          expect(p2!.isUnlocked, isFalse);

          await db.close();
        },
      );
    }

    test('All 400 levels are complete sessions with stable exercise IDs', () {
      final levelIds = <String>{};
      var levelCount = 0;

      for (final trackId in trackIds) {
        final track = LevelJsonParser.parse(
          File(LevelAssetLoader.assetPathForTrack(trackId)).readAsStringSync(),
          requireComplete: true,
        );
        expect(track.version, 3);
        for (final level in track.levels) {
          levelCount++;
          expect(
            levelIds.add(level.id),
            isTrue,
            reason: 'Duplicate ${level.id}',
          );
          expect(level.exercises, isNotEmpty);
          final idsInLevel = <String>{};
          for (final exercise in level.exercises) {
            expect(exercise.id, isNotEmpty);
            expect(idsInLevel.add(exercise.id), isTrue);
            expect(exercise.name, isNotEmpty);
            expect(exercise.sets, greaterThan(0));
            expect(
              (exercise.targetReps ?? 0) > 0 ||
                  (exercise.targetHoldSeconds ?? 0) > 0,
              isTrue,
            );
            if (exercise.requiresWeight) {
              expect(exercise.equipment.toLowerCase(), isNot('bodyweight'));
            }
          }
        }
      }

      expect(levelCount, 400);
    });
  });
}
