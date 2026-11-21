import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/levels/data/level_evaluator.dart';
import 'package:forge_fitness/features/levels/data/level_json_parser.dart';
import 'package:forge_fitness/features/levels/data/level_loader.dart';
import 'package:forge_fitness/features/levels/data/level_models.dart';
import 'package:forge_fitness/features/levels/data/level_providers.dart';
import 'package:forge_fitness/features/levels/data/level_repository.dart';
import 'package:forge_fitness/features/levels/presentation/track_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

TrackDefinition _buildTestTrack({
  String trackId = TrackIds.homePushups,
  String trackName = 'Push-up Mastery',
  String category = 'home',
  required List<LevelDefinition> levels,
}) {
  return TrackDefinition(
    schemaVersion: 1,
    trackId: trackId,
    trackName: trackName,
    category: category,
    version: 1,
    sections: [
      SectionDefinition(
        id: 'sec_01',
        title: 'Section 1',
        order: 1,
        levelStart: 1,
        levelEnd: levels.length,
      ),
    ],
    levels: levels,
  );
}

LevelDefinition _lvl(
  int number,
  List<ExerciseTargetDefinition> exercises, {
  String prefix = 'lvl',
}) {
  return LevelDefinition(
    id: '${prefix}_${number.toString().padLeft(2, '0')}',
    number: number,
    sectionId: 'sec_01',
    title: 'Level $number',
    exercises: exercises,
  );
}

Future<int> _createCompletedSession(
  AppDatabase db, {
  required String name,
  required List<({String? masteryId, String exerciseName, List<SessionSetsCompanion> sets})>
      exercises,
}) async {
  final now = DateTime(2026, 5, 1, 10);
  final sessionId = await db
      .into(db.workoutSessions)
      .insert(
        WorkoutSessionsCompanion.insert(
          name: name,
          startedAt: now,
          completedAt: Value(now.add(const Duration(minutes: 30))),
        ),
      );
  for (int i = 0; i < exercises.length; i++) {
    final ex = exercises[i];
    final exId = await db
        .into(db.sessionExercises)
        .insert(
          SessionExercisesCompanion.insert(
            sessionId: sessionId,
            masteryExerciseId: Value(ex.masteryId),
            name: ex.exerciseName,
            category: 'Strength',
            equipment: 'Bodyweight',
            position: i,
          ),
        );
    for (int s = 0; s < ex.sets.length; s++) {
      final setComp = ex.sets[s];
      await db
          .into(db.sessionSets)
          .insert(
            setComp.copyWith(
              sessionExerciseId: Value(exId),
              position: Value(s),
            ),
          );
    }
  }
  return sessionId;
}

SessionSetsCompanion _doneSet({
  int? reps,
  int? holdSeconds,
  double? weightKg,
  double? assistanceKg,
  bool isCompleted = true,
}) =>
    SessionSetsCompanion.insert(
      sessionExerciseId: 0,
      position: 0,
      reps: Value(reps),
      holdSeconds: Value(holdSeconds),
      weightKg: Value(weightKg),
      assistanceKg: Value(assistanceKg),
      isCompleted: Value(isCompleted),
    );

void main() {
  group('Smart Level Skipping — Core Progression & Edge Cases', () {
    late AppDatabase db;
    late LevelRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.initialize();
      repo = LevelRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      '1 & 2. Level 2 qualifies through Level 5, stops at Level 6 (unperformed exercise), does not skip Level 6 or 7',
      () async {
        final track = _buildTestTrack(
          levels: [
            _lvl(1, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 6,
              ),
            ]),
            _lvl(2, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 8,
              ),
            ]),
            _lvl(3, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 10,
              ),
            ]),
            _lvl(4, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 12,
              ),
            ]),
            _lvl(5, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 15,
              ),
            ]),
            // Level 6 introduces an unperformed exercise (diamond_pushup).
            _lvl(6, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 15,
              ),
              ExerciseTargetDefinition(
                id: 'diamond_pushup',
                name: 'Diamond Push-ups',
                sets: 2,
                targetReps: 8,
              ),
            ]),
            // Level 7 only uses standard_pushup — MUST NOT be jumped over Level 6!
            _lvl(7, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 3,
                targetReps: 15,
              ),
            ]),
          ],
        );

        await repo.syncTrack(track);

        // Pass Level 1 first so Level 2 is active.
        final s1 = await _createCompletedSession(
          db,
          name: 'Lvl 1',
          exercises: [
            (
              masteryId: 'standard_pushup',
              exerciseName: 'Standard Push-ups',
              sets: [_doneSet(reps: 6), _doneSet(reps: 6), _doneSet(reps: 6)],
            ),
          ],
        );
        await repo.finalizeLevelAttempt(
          track: track,
          level: track.getLevelByNumber(1)!,
          sessionId: s1,
          isAbandoned: false,
        );

        // Now perform Level 2 with 3x16 reps — qualifies for L2, L3, L4, L5.
        final s2 = await _createCompletedSession(
          db,
          name: 'Lvl 2 Strong Session',
          exercises: [
            (
              masteryId: 'standard_pushup',
              exerciseName: 'Standard Push-ups',
              sets: [
                _doneSet(reps: 16),
                _doneSet(reps: 16),
                _doneSet(reps: 16),
              ],
            ),
          ],
        );

        final eval = await repo.finalizeLevelAttempt(
          track: track,
          level: track.getLevelByNumber(2)!,
          sessionId: s2,
          isAbandoned: false,
        );

        expect(eval.isPassed, isTrue);
        expect(eval.completedLevelNumber, 2);
        expect(eval.autoSkippedLevelNumbers, [3, 4, 5]);
        expect(eval.nextUnlockedLevelNumber, 6);
        expect(eval.trackCompleted, isFalse);

        final p2 = (await repo.getProgress(track.trackId, 'lvl_02'))!;
        final p3 = (await repo.getProgress(track.trackId, 'lvl_03'))!;
        final p4 = (await repo.getProgress(track.trackId, 'lvl_04'))!;
        final p5 = (await repo.getProgress(track.trackId, 'lvl_05'))!;
        final p6 = (await repo.getProgress(track.trackId, 'lvl_06'))!;
        final p7 = (await repo.getProgress(track.trackId, 'lvl_07'))!;

        expect(p2.completionStatus, LevelCompletionStatus.completed);
        expect(p2.isPassed, isTrue);

        for (final p in [p3, p4, p5]) {
          expect(p.completionStatus, LevelCompletionStatus.autoSkipped);
          expect(p.isPassed, isTrue);
          expect(p.isUnlocked, isTrue);
          expect(p.autoSkippedByAttemptId, eval.attemptId);
          expect(p.autoSkippedBySessionId, s2);
          expect(p.autoSkipReason, isNotNull);
          expect(p.attemptsCount, 0); // No fabricated attempts!
        }

        // Level 6 is unlocked and available; Level 7 remains locked!
        expect(p6.isUnlocked, isTrue);
        expect(p6.isPassed, isFalse);
        expect(p6.completionStatus, LevelCompletionStatus.available);

        expect(p7.isUnlocked, isFalse);
        expect(p7.isPassed, isFalse);
        expect(p7.completionStatus, LevelCompletionStatus.locked);

        // Verify no fabricated attempt records exist for Levels 3, 4, 5.
        expect(await repo.getAttemptsForLevel(track.trackId, 3), isEmpty);
        expect(await repo.getAttemptsForLevel(track.trackId, 4), isEmpty);
        expect(await repo.getAttemptsForLevel(track.trackId, 5), isEmpty);
      },
    );

    test('3. Insufficient sets prevents skipping; extra sets allow skipping', () async {
      final track = _buildTestTrack(
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 3,
              targetReps: 10,
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 4,
              targetReps: 10,
            ),
          ]),
          _lvl(3, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 5,
              targetReps: 10,
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      // 3 sets of 20 reps passes Level 1, but NOT Level 2 (requires 4 sets).
      final s1 = await _createCompletedSession(
        db,
        name: '3 sets',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [_doneSet(reps: 20), _doneSet(reps: 20), _doneSet(reps: 20)],
          ),
        ],
      );
      final eval1 = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      expect(eval1.isPassed, isTrue);
      expect(eval1.autoSkippedLevelNumbers, isEmpty);
      expect(eval1.nextUnlockedLevelNumber, 2);

      // 5 completed sets on Level 2 qualifies Level 2 AND skips Level 3!
      final s2 = await _createCompletedSession(
        db,
        name: '5 sets',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [
              _doneSet(reps: 10),
              _doneSet(reps: 10),
              _doneSet(reps: 10),
              _doneSet(reps: 10),
              _doneSet(reps: 10),
            ],
          ),
        ],
      );
      final eval2 = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(2)!,
        sessionId: s2,
        isAbandoned: false,
      );
      expect(eval2.isPassed, isTrue);
      expect(eval2.autoSkippedLevelNumbers, [3]);
      expect(eval2.trackCompleted, isTrue);
    });

    test('4. One failed or incomplete set prevents skipping that level', () async {
      final track = _buildTestTrack(
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 3,
              targetReps: 8,
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 3,
              targetReps: 12,
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      // Set 3 has 11 reps (passes Level 1's 8 reps, fails Level 2's 12 reps),
      // plus an incomplete 4th set of 15 reps that MUST NOT count.
      final s1 = await _createCompletedSession(
        db,
        name: 'Incomplete 4th set',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [
              _doneSet(reps: 15),
              _doneSet(reps: 15),
              _doneSet(reps: 11),
              _doneSet(reps: 15, isCompleted: false),
            ],
          ),
        ],
      );

      final eval = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, isEmpty);
      expect(eval.nextUnlockedLevelNumber, 2);
    });

    test('5. Same total reps with wrong per-set distribution does NOT skip', () async {
      final track = _buildTestTrack(
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 3,
              targetReps: 5,
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 3,
              targetReps: 10, // Total 30 reps required (10 per set)
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      // 15 + 10 + 5 = 30 total reps, but set 3 is only 5 < 10.
      final s1 = await _createCompletedSession(
        db,
        name: 'Uneven reps',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [_doneSet(reps: 15), _doneSet(reps: 10), _doneSet(reps: 5)],
          ),
        ],
      );

      final eval = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, isEmpty);
      expect(eval.nextUnlockedLevelNumber, 2);
    });

    test('6. Strict exercise matching rejects different variations', () {
      final pairs = [
        ('standard_pushup', 'Standard Push-ups', 'diamond_pushup', 'Diamond Push-ups'),
        ('pike_pushup', 'Pike Push-ups', 'handstand_pushup', 'Handstand Push-ups'),
        ('assisted_pullup', 'Assisted Pull-ups', 'strict_pullup', 'Strict Pull-ups'),
        ('barbell_bench_press', 'Barbell Bench Press', 'dumbbell_bench_press', 'Dumbbell Bench Press'),
      ];

      for (final (reqId, reqName, actualId, actualName) in pairs) {
        final level = _lvl(1, [
          ExerciseTargetDefinition(
            id: reqId,
            name: reqName,
            sets: 3,
            targetReps: 8,
          ),
        ]);
        final ex = SessionExercise(
          id: 1,
          sessionId: 1,
          masteryExerciseId: actualId,
          name: actualName,
          category: 'Strength',
          equipment: 'Bodyweight',
          notes: '',
          position: 0,
        );
        const sets = [
          SessionSet(id: 1, sessionExerciseId: 1, position: 0, reps: 20, isCompleted: true),
          SessionSet(id: 2, sessionExerciseId: 1, position: 1, reps: 20, isCompleted: true),
          SessionSet(id: 3, sessionExerciseId: 1, position: 2, reps: 20, isCompleted: true),
        ];

        final res = LevelEvaluator.evaluate(
          level: level,
          exercises: [ex],
          sets: sets,
          isFinished: true,
          isAbandoned: false,
        );
        expect(
          res.isPassed,
          isFalse,
          reason: '$actualId must not satisfy $reqId',
        );
      }

      // Even if display name matches, a mismatched masteryExerciseId MUST fail.
      final spoofed = LevelEvaluator.evaluate(
        level: _lvl(1, const [
          ExerciseTargetDefinition(
            id: 'standard_pushup',
            name: 'Standard Push-ups',
            sets: 1,
            targetReps: 5,
          ),
        ]),
        exercises: const [
          SessionExercise(
            id: 1,
            sessionId: 1,
            masteryExerciseId: 'diamond_pushup',
            name: 'Standard Push-ups',
            category: 'Strength',
            equipment: 'Bodyweight',
            notes: '',
            position: 0,
          ),
        ],
        sets: const [
          SessionSet(id: 1, sessionExerciseId: 1, position: 0, reps: 10, isCompleted: true),
        ],
        isFinished: true,
        isAbandoned: false,
      );
      expect(spoofed.isPassed, isFalse);
    });

    test('7 & 8. Weighted and assistance progression validation', () async {
      final track = _buildTestTrack(
        trackId: TrackIds.homePullups,
        trackName: 'Pull-up Mastery',
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'weighted_pullup',
              name: 'Weighted Pull-ups',
              sets: 3,
              targetReps: 5,
              targetWeightKg: 5,
            ),
            ExerciseTargetDefinition(
              id: 'assisted_dip',
              name: 'Assisted Dips',
              sets: 2,
              targetReps: 8,
              targetAssistanceKg: 20,
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'weighted_pullup',
              name: 'Weighted Pull-ups',
              sets: 3,
              targetReps: 5,
              targetWeightKg: 10,
            ),
            ExerciseTargetDefinition(
              id: 'assisted_dip',
              name: 'Assisted Dips',
              sets: 2,
              targetReps: 8,
              targetAssistanceKg: 15,
            ),
          ]),
          _lvl(3, const [
            ExerciseTargetDefinition(
              id: 'weighted_pullup',
              name: 'Weighted Pull-ups',
              sets: 3,
              targetReps: 5,
              targetWeightKg: 15,
            ),
            ExerciseTargetDefinition(
              id: 'assisted_dip',
              name: 'Assisted Dips',
              sets: 2,
              targetReps: 8,
              targetAssistanceKg: 10,
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      // Weight 12kg (>=10, <15) and assistance 12kg (<=15, >10) -> completes L1, auto-skips L2, stops at L3.
      final s1 = await _createCompletedSession(
        db,
        name: 'Weighted + Assisted',
        exercises: [
          (
            masteryId: 'weighted_pullup',
            exerciseName: 'Weighted Pull-ups',
            sets: [
              _doneSet(reps: 6, weightKg: 12),
              _doneSet(reps: 6, weightKg: 12),
              _doneSet(reps: 6, weightKg: 12),
            ],
          ),
          (
            masteryId: 'assisted_dip',
            exerciseName: 'Assisted Dips',
            sets: [
              _doneSet(reps: 10, assistanceKg: 12),
              _doneSet(reps: 10, assistanceKg: 12),
            ],
          ),
        ],
      );

      final eval = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, [2]);
      expect(eval.nextUnlockedLevelNumber, 3);

      // Excess assistance (16kg > 15kg allowed on L2) fails L2.
      final excessAssistEval = LevelEvaluator.evaluate(
        level: track.getLevelByNumber(2)!,
        exercises: const [
          SessionExercise(
            id: 1,
            sessionId: 1,
            masteryExerciseId: 'weighted_pullup',
            name: 'Weighted Pull-ups',
            category: 'Strength',
            equipment: 'Pull-up bar',
            notes: '',
            position: 0,
          ),
          SessionExercise(
            id: 2,
            sessionId: 1,
            masteryExerciseId: 'assisted_dip',
            name: 'Assisted Dips',
            category: 'Strength',
            equipment: 'Assisted machine',
            notes: '',
            position: 1,
          ),
        ],
        sets: const [
          SessionSet(id: 1, sessionExerciseId: 1, position: 0, reps: 5, weightKg: 10, isCompleted: true),
          SessionSet(id: 2, sessionExerciseId: 1, position: 1, reps: 5, weightKg: 10, isCompleted: true),
          SessionSet(id: 3, sessionExerciseId: 1, position: 2, reps: 5, weightKg: 10, isCompleted: true),
          SessionSet(id: 4, sessionExerciseId: 2, position: 0, reps: 8, assistanceKg: 16, isCompleted: true),
          SessionSet(id: 5, sessionExerciseId: 2, position: 1, reps: 8, assistanceKg: 12, isCompleted: true),
        ],
        isFinished: true,
        isAbandoned: false,
      );
      expect(excessAssistEval.isPassed, isFalse);
    });

    test('8b. Baseline percentage tier increase stops auto-skipping', () async {
      final track = _buildTestTrack(
        trackId: TrackIds.gymPush,
        trackName: 'Gym Push',
        category: 'gym',
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'dumbbell_bench_press',
              name: 'Dumbbell Bench Press',
              sets: 3,
              targetReps: 8,
              baselineLoadPercent: 100.0,
              loadDescription: '100% baseline per hand',
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'dumbbell_bench_press',
              name: 'Dumbbell Bench Press',
              sets: 3,
              targetReps: 10,
              baselineLoadPercent: 100.0,
              loadDescription: '100% baseline per hand',
            ),
          ]),
          _lvl(3, const [
            ExerciseTargetDefinition(
              id: 'dumbbell_bench_press',
              name: 'Dumbbell Bench Press',
              sets: 3,
              targetReps: 9,
              baselineLoadPercent: 102.5,
              loadDescription: '102.5% baseline per hand',
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      final s1 = await _createCompletedSession(
        db,
        name: 'Gym Push L1',
        exercises: [
          (
            masteryId: 'dumbbell_bench_press',
            exerciseName: 'Dumbbell Bench Press',
            sets: [
              _doneSet(reps: 10, weightKg: 20),
              _doneSet(reps: 10, weightKg: 20),
              _doneSet(reps: 10, weightKg: 20),
            ],
          ),
        ],
      );

      final eval = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      // Skips Level 2 (same 100% baseline, 10 reps met), stops at Level 3 (102.5% baseline).
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, [2]);
      expect(eval.nextUnlockedLevelNumber, 3);
    });

    test('9. Timed holds and unilateral (per-side) targets validate accurately', () async {
      final track = _buildTestTrack(
        trackId: TrackIds.homePullups,
        trackName: 'Pull-up Mastery',
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'dead_hang',
              name: 'Dead Hang',
              sets: 2,
              targetHoldSeconds: 20,
            ),
            ExerciseTargetDefinition(
              id: 'archer_row',
              name: 'Archer Row',
              sets: 2,
              targetReps: 6,
              perSide: true, // requires 4 qualifying sets
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'dead_hang',
              name: 'Dead Hang',
              sets: 2,
              targetHoldSeconds: 30,
            ),
            ExerciseTargetDefinition(
              id: 'archer_row',
              name: 'Archer Row',
              sets: 2,
              targetReps: 8,
              perSide: true, // requires 4 qualifying sets
            ),
          ]),
          _lvl(3, const [
            ExerciseTargetDefinition(
              id: 'dead_hang',
              name: 'Dead Hang',
              sets: 2,
              targetHoldSeconds: 45,
            ),
            ExerciseTargetDefinition(
              id: 'archer_row',
              name: 'Archer Row',
              sets: 3,
              targetReps: 8,
              perSide: true, // requires 6 qualifying sets
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      // 2x35s dead hang + 4x8 archer rows (2 left + 2 right) -> completes L1, skips L2, stops at L3.
      final s1 = await _createCompletedSession(
        db,
        name: 'Holds + Unilateral',
        exercises: [
          (
            masteryId: 'archer_row', // Deliberately reversed order!
            exerciseName: 'Archer Row',
            sets: [
              _doneSet(reps: 8),
              _doneSet(reps: 8),
              _doneSet(reps: 8),
              _doneSet(reps: 8),
            ],
          ),
          (
            masteryId: 'dead_hang',
            exerciseName: 'Dead Hang',
            sets: [_doneSet(holdSeconds: 35), _doneSet(holdSeconds: 35)],
          ),
          // Extra exercise is allowed
          (
            masteryId: 'hollow_hold',
            exerciseName: 'Hollow Body Hold',
            sets: [_doneSet(holdSeconds: 40)],
          ),
        ],
      );

      final eval = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, [2]);
      expect(eval.nextUnlockedLevelNumber, 3);
    });

    test('10. Duplicate finalization is atomic and idempotent', () async {
      final track = _buildTestTrack(
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 2,
              targetReps: 5,
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 2,
              targetReps: 10,
            ),
          ]),
          _lvl(3, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 2,
              targetReps: 15,
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      final s1 = await _createCompletedSession(
        db,
        name: 'Idempotent session',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [_doneSet(reps: 12), _doneSet(reps: 12)],
          ),
        ],
      );

      final first = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );
      final second = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );

      expect(first.autoSkippedLevelNumbers, [2]);
      expect(second.autoSkippedLevelNumbers, [2]);
      expect(second.nextUnlockedLevelNumber, 3);
      expect(second.attemptId, first.attemptId);

      // No duplicate attempts or inflated counts.
      expect(await repo.getAttemptsForLevel(track.trackId, 1), hasLength(1));
      expect((await repo.getProgress(track.trackId, 'lvl_01'))!.attemptsCount, 1);
      expect((await repo.getProgress(track.trackId, 'lvl_02'))!.completionStatus, LevelCompletionStatus.autoSkipped);
    });

    test('11. All 5 tracks remain completely independent (using real 400-level V3 JSON)', () async {
      final tracks = <String, TrackDefinition>{};
      for (final trackId in TrackIds.all) {
        final raw = File(
          LevelAssetLoader.assetPathForTrack(trackId),
        ).readAsStringSync();
        final track = LevelJsonParser.parse(raw, requireComplete: true);
        expect(track.version, 3);
        tracks[trackId] = track;
        await repo.syncTrack(track);
      }

      // Perform Level 1 of home_pushups with high reps that satisfy Level 1 & Level 2+.
      final pushTrack = tracks[TrackIds.homePushups]!;
      final lvl1 = pushTrack.getLevelByNumber(1)!;
      final sessionId = await repo.startLevelSession(
        track: pushTrack,
        level: lvl1,
      );

      // Complete all sets with high reps/hold duration so Level 1 passes and skips ahead.
      final sets = await db.select(db.sessionSets).get();
      for (final s in sets) {
        await (db.update(db.sessionSets)..where((t) => t.id.equals(s.id)))
            .write(
              SessionSetsCompanion(
                isCompleted: const Value(true),
                reps: s.targetReps != null ? const Value(25) : const Value.absent(),
                holdSeconds: s.targetHoldSeconds != null
                    ? const Value(60)
                    : const Value.absent(),
              ),
            );
      }
      await (db.update(db.workoutSessions)..where((s) => s.id.equals(sessionId)))
          .write(WorkoutSessionsCompanion(completedAt: Value(DateTime.now())));

      final eval = await repo.finalizeLevelAttempt(
        track: pushTrack,
        level: lvl1,
        sessionId: sessionId,
        isAbandoned: false,
      );
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, isNotEmpty);

      // All other 4 tracks must still be untouched (only Level 1 available, Level 2 locked).
      for (final otherId in TrackIds.all.where((id) => id != TrackIds.homePushups)) {
        final other = tracks[otherId]!;
        final p1 = (await repo.getProgress(otherId, other.levels[0].id))!;
        final p2 = (await repo.getProgress(otherId, other.levels[1].id))!;
        expect(p1.isUnlocked, isTrue);
        expect(p1.isPassed, isFalse);
        expect(p2.isUnlocked, isFalse);
        expect(p2.isPassed, isFalse);
      }
    });

    test('12. Preserves existing history, never downgrades completed levels, and migrates v5 -> v6 safely', () async {
      final track = _buildTestTrack(
        levels: [
          _lvl(1, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 2,
              targetReps: 5,
            ),
          ]),
          _lvl(2, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 2,
              targetReps: 8,
            ),
          ]),
          _lvl(3, const [
            ExerciseTargetDefinition(
              id: 'standard_pushup',
              name: 'Standard Push-ups',
              sets: 2,
              targetReps: 10,
            ),
          ]),
        ],
      );
      await repo.syncTrack(track);

      // Normally complete Level 1, then Level 2.
      final s1 = await _createCompletedSession(
        db,
        name: 'Normal L1',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [_doneSet(reps: 5), _doneSet(reps: 5)],
          ),
        ],
      );
      await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1,
        isAbandoned: false,
      );

      final s2 = await _createCompletedSession(
        db,
        name: 'Normal L2',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [_doneSet(reps: 8), _doneSet(reps: 8)],
          ),
        ],
      );
      await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(2)!,
        sessionId: s2,
        isAbandoned: false,
      );

      // Repeat Level 1 with 12 reps (qualifies through Level 3).
      final s1Replay = await _createCompletedSession(
        db,
        name: 'Replay L1 Strong',
        exercises: [
          (
            masteryId: 'standard_pushup',
            exerciseName: 'Standard Push-ups',
            sets: [_doneSet(reps: 12), _doneSet(reps: 12)],
          ),
        ],
      );
      final replayEval = await repo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: s1Replay,
        isAbandoned: false,
      );

      // Level 2 MUST remain `completed` (NOT downgraded to `auto_skipped`),
      // while Level 3 becomes `auto_skipped`.
      final p2 = (await repo.getProgress(track.trackId, 'lvl_02'))!;
      final p3 = (await repo.getProgress(track.trackId, 'lvl_03'))!;
      expect(p2.completionStatus, LevelCompletionStatus.completed);
      expect(p2.autoSkippedByAttemptId, isNull);
      expect(p3.completionStatus, LevelCompletionStatus.autoSkipped);
      expect(replayEval.autoSkippedLevelNumbers, [3]);

      // All 3 sessions are still intact in WorkoutSessions.
      expect(await db.select(db.workoutSessions).get(), hasLength(3));
    });

    test('Heterogeneous set targets match deterministically without reusing any actual set twice', () {
      const level = LevelDefinition(
        id: 'het_01',
        number: 1,
        sectionId: 'sec_01',
        title: 'Heterogeneous Pyramid',
        exercises: [
          ExerciseTargetDefinition(
            id: 'standard_pushup',
            name: 'Standard Push-ups',
            sets: 2,
            setTargets: [
              SetTargetRequirement(targetReps: 8),
              SetTargetRequirement(targetReps: 12),
            ],
          ),
        ],
      );
      const ex = SessionExercise(
        id: 1,
        sessionId: 1,
        masteryExerciseId: 'standard_pushup',
        name: 'Standard Push-ups',
        category: 'Strength',
        equipment: 'Bodyweight',
        notes: '',
        position: 0,
      );

      // [12, 9] satisfies [8, 12] via matching 12->12 and 9->8.
      final passEval = LevelEvaluator.evaluate(
        level: level,
        exercises: const [ex],
        sets: const [
          SessionSet(id: 1, sessionExerciseId: 1, position: 0, reps: 12, isCompleted: true),
          SessionSet(id: 2, sessionExerciseId: 1, position: 1, reps: 9, isCompleted: true),
        ],
        isFinished: true,
        isAbandoned: false,
      );
      expect(passEval.isPassed, isTrue);

      // Only one set of 15 reps cannot be reused to satisfy BOTH targets!
      final singleSetEval = LevelEvaluator.evaluate(
        level: level,
        exercises: const [ex],
        sets: const [
          SessionSet(id: 1, sessionExerciseId: 1, position: 0, reps: 15, isCompleted: true),
        ],
        isFinished: true,
        isAbandoned: false,
      );
      expect(singleSetEval.isPassed, isFalse);

      // [12, 7] fails because 7 < 8.
      final failEval = LevelEvaluator.evaluate(
        level: level,
        exercises: const [ex],
        sets: const [
          SessionSet(id: 1, sessionExerciseId: 1, position: 0, reps: 12, isCompleted: true),
          SessionSet(id: 2, sessionExerciseId: 1, position: 1, reps: 7, isCompleted: true),
        ],
        isFinished: true,
        isAbandoned: false,
      );
      expect(failEval.isPassed, isFalse);
    });

    test('Schema v5 -> v6 migration preserves existing completed/unlocked progress', () async {
      final dir = await Directory.systemTemp.createTemp('forge_v5_v6_test_');
      final file = File('${dir.path}/forge.sqlite');
      var diskDb = AppDatabase.forTesting(NativeDatabase(file));
      try {
        await diskDb.initialize();
        // Simulate a v5 database by dropping the v6 columns via table rebuild & setting PRAGMA user_version = 5.
        await diskDb.customStatement('PRAGMA foreign_keys = OFF');
        await diskDb.customStatement('DROP TABLE level_progress_records');
        await diskDb.customStatement('''
          CREATE TABLE level_progress_records (
            track_id TEXT NOT NULL,
            level_id TEXT NOT NULL,
            level_number INTEGER NOT NULL,
            is_unlocked INTEGER NOT NULL DEFAULT 0,
            is_passed INTEGER NOT NULL DEFAULT 0,
            unlocked_at INTEGER,
            passed_at INTEGER,
            attempts_count INTEGER NOT NULL DEFAULT 0,
            best_attempt_id INTEGER,
            PRIMARY KEY (track_id, level_id)
          )
        ''');
        await diskDb.customStatement('''
          INSERT INTO level_progress_records
            (track_id, level_id, level_number, is_unlocked, is_passed, attempts_count)
          VALUES
            ('home_pushups', 'lvl_01', 1, 1, 1, 2),
            ('home_pushups', 'lvl_02', 2, 1, 0, 0),
            ('home_pushups', 'lvl_03', 3, 0, 0, 0)
        ''');
        await diskDb.customStatement('PRAGMA user_version = 5');
        await diskDb.close();

        // Reopen with v6 schema -> triggers onUpgrade(5 -> 6).
        diskDb = AppDatabase.forTesting(NativeDatabase(file));
        await diskDb.initialize();

        final rows = await (diskDb.select(diskDb.levelProgressRecords)
              ..orderBy([(p) => OrderingTerm.asc(p.levelNumber)]))
            .get();
        expect(rows, hasLength(3));
        expect(rows[0].completionStatus, LevelCompletionStatus.completed);
        expect(rows[0].attemptsCount, 2);
        expect(rows[1].completionStatus, LevelCompletionStatus.available);
        expect(rows[2].completionStatus, LevelCompletionStatus.locked);
      } finally {
        await diskDb.close();
        await dir.delete(recursive: true);
      }
    });
  });

  group('Smart Level Skipping — UI Summary & Level List States', () {
    testWidgets(
      'TrackDetailScreen distinguishes Completed, Auto-skipped, Available, Locked and shows skip details',
      (tester) async {
        final track = _buildTestTrack(
          levels: [
            _lvl(1, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 2,
                targetReps: 5,
              ),
            ]),
            _lvl(2, const [
              ExerciseTargetDefinition(
                id: 'standard_pushup',
                name: 'Standard Push-ups',
                sets: 2,
                targetReps: 8,
              ),
            ]),
            _lvl(3, const [
              ExerciseTargetDefinition(
                id: 'diamond_pushup',
                name: 'Diamond Push-ups',
                sets: 2,
                targetReps: 8,
              ),
            ]),
            _lvl(4, const [
              ExerciseTargetDefinition(
                id: 'diamond_pushup',
                name: 'Diamond Push-ups',
                sets: 2,
                targetReps: 10,
              ),
            ]),
          ],
        );

        final (progressRows, attemptRows) = await tester.runAsync(() async {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          await db.initialize();
          final repo = LevelRepository(db);
          await repo.syncTrack(track);

          // Complete L1 with 10 reps -> L1 COMPLETED, L2 AUTO-SKIPPED, L3 AVAILABLE, L4 LOCKED.
          final s1 = await _createCompletedSession(
            db,
            name: 'Strong L1',
            exercises: [
              (
                masteryId: 'standard_pushup',
                exerciseName: 'Standard Push-ups',
                sets: [_doneSet(reps: 10), _doneSet(reps: 10)],
              ),
            ],
          );
          await repo.finalizeLevelAttempt(
            track: track,
            level: track.getLevelByNumber(1)!,
            sessionId: s1,
            isAbandoned: false,
          );
          final progress = await (db.select(db.levelProgressRecords)
                ..where((p) => p.trackId.equals(track.trackId))
                ..orderBy([(p) => OrderingTerm.asc(p.levelNumber)]))
              .get();
          final attempts = await (db.select(db.levelAttempts)
                ..where((a) => a.trackId.equals(track.trackId)))
              .get();
          await db.close();
          return (progress, attempts);
        }) ??
            (const <LevelProgressRecord>[], const <LevelAttempt>[]);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              trackLoaderProvider(track.trackId).overrideWith(
                (ref) async => TrackLoaded(track),
              ),
              trackProgressStreamProvider(track.trackId).overrideWith(
                (ref) => Stream.value(progressRows),
              ),
              trackAttemptsStreamProvider(track.trackId).overrideWith(
                (ref) => Stream.value(attemptRows),
              ),
              exerciseBaselinesStreamProvider.overrideWith(
                (ref) => Stream.value(const []),
              ),
            ],
            child: MaterialApp(
              theme: ThemeData.dark(),
              home: TrackDetailScreen(trackId: track.trackId),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('COMPLETED'), findsOneWidget);
        expect(find.text('AUTO-SKIPPED'), findsOneWidget);
        expect(find.text('AVAILABLE'), findsOneWidget);
        expect(find.text('LOCKED'), findsOneWidget);

        // Expand Level 2 (auto-skipped) to inspect reason & qualifying attempt.
        await tester.tap(find.text('Level 2'));
        await tester.pumpAndSettle();

        expect(find.text('AUTO-SKIPPED DETAILS'), findsOneWidget);
        expect(find.text('Inspect Qualifying Workout'), findsOneWidget);
      },
    );

    testWidgets(
      'showLevelCompletionSummaryDialog shows current level, auto-skipped levels, and next unlocked level',
      (tester) async {
        final track = _buildTestTrack(
          levels: [
            for (int i = 1; i <= 6; i++)
              _lvl(i, const [
                ExerciseTargetDefinition(
                  id: 'standard_pushup',
                  name: 'Standard Push-ups',
                  sets: 2,
                  targetReps: 5,
                ),
              ]),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: Builder(
              builder: (context) => Scaffold(
                body: FilledButton(
                  onPressed: () {
                    showLevelCompletionSummaryDialog(
                      context,
                      track: track,
                      level: track.getLevelByNumber(2)!,
                      result: const LevelEvaluationResult(
                        isPassed: true,
                        exerciseResults: [],
                        completedLevelNumber: 2,
                        autoSkippedLevelNumbers: [3, 4, 5],
                        nextUnlockedLevelNumber: 6,
                      ),
                    );
                  },
                  child: const Text('Show'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();

        expect(find.text('Workout Completed!'), findsOneWidget);
        expect(find.text('Current level completed: Level 2'), findsOneWidget);
        expect(
          find.text('Automatically completed: Levels 3, 4, 5'),
          findsOneWidget,
        );
        expect(find.text('Next unlocked level: Level 6'), findsOneWidget);
      },
    );
  });
}
