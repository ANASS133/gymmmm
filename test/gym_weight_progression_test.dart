import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/levels/data/baseline_repository.dart';
import 'package:forge_fitness/features/levels/data/gym_weight_progression.dart';
import 'package:forge_fitness/features/levels/data/level_json_parser.dart';
import 'package:forge_fitness/features/levels/data/level_loader.dart';
import 'package:forge_fitness/features/levels/data/level_models.dart';
import 'package:forge_fitness/features/levels/data/level_providers.dart';
import 'package:forge_fitness/features/levels/data/level_repository.dart';
import 'package:forge_fitness/features/levels/presentation/track_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Hybrid Gym Weight Progression — Calculator & Equipment Rules', () {
    test('2 & 3. Multiplier-to-kg conversion and deterministic ceiling rounding', () {
      final baseline = ExerciseBaseline(
        exerciseId: 'barbell_bench_press',
        workingWeightKg: 30,
        referenceSets: 3,
        referenceReps: 10,
        loadType: ExerciseLoadType.barbell,
        barWeightKg: 20,
        availablePlatesCsv: '20, 10, 5, 2.5, 1.25',
        configuredAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      // 100% -> 30 kg exact
      final r100 = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'barbell_bench_press',
          name: 'Barbell Bench Press',
          sets: 3,
          targetReps: 10,
          baselineLoadPercent: 100,
        ),
        baseline: baseline,
      );
      expect(r100.rawTargetWeightKg, closeTo(30.0, 1e-6));
      expect(r100.resolvedTargetWeightKg, 30.0);
      expect(r100.targetSummary, '3 × 10 — 30 kg');

      // 110% -> 33 kg raw -> rounds UP to 35 kg with 2.5 kg plate steps (20 + 2*5 + 2*2.5 = 35? Wait: 20 + 2*5 + 2*1.25 = 32.5 < 33, so 35.0!)
      final r110 = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'barbell_bench_press',
          name: 'Barbell Bench Press',
          sets: 3,
          targetReps: 10,
          baselineLoadPercent: 110,
        ),
        baseline: baseline,
      );
      expect(r110.rawTargetWeightKg, closeTo(33.0, 1e-6));
      expect(r110.resolvedTargetWeightKg, 35.0);
      expect(r110.resolvedTargetWeightKg! >= r110.rawTargetWeightKg!, isTrue);

      // 120% -> 36 kg raw -> 20 + 2*5 + 2*2.5 + 2*1.25 = 37.5 kg
      final r120 = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'barbell_bench_press',
          name: 'Barbell Bench Press',
          sets: 3,
          targetReps: 10,
          baselineLoadPercent: 120,
        ),
        baseline: baseline,
      );
      expect(r120.rawTargetWeightKg, closeTo(36.0, 1e-6));
      expect(r120.resolvedTargetWeightKg, 37.5);
    });

    test('4. Barbell total-weight calculation respects bar weight and available plates', () {
      // Standard 20 kg bar with only [20, 10, 5] plates -> only 20, 30, 40, 50... achievable
      expect(
        GymWeightProgression.roundBarbellTotalKg(
          33.0,
          barWeightKg: 20.0,
          availablePlatesKg: const [20, 10, 5],
        ),
        40.0,
      );

      // 15 kg technique bar with [10, 5, 2.5, 1.25] -> 15 + 2*5 + 2*2.5 = 30.0
      expect(
        GymWeightProgression.roundBarbellTotalKg(
          29.0,
          barWeightKg: 15.0,
          availablePlatesKg: const [10, 5, 2.5, 1.25],
        ),
        30.0,
      );

      // Never returns less than the bar weight itself
      expect(
        GymWeightProgression.roundBarbellTotalKg(12.0, barWeightKg: 20.0),
        20.0,
      );
    });

    test('5. Dumbbell per-hand representation and non-uniform rack weights', () {
      final baseline = ExerciseBaseline(
        exerciseId: 'shoulder_press',
        workingWeightKg: 10,
        referenceSets: 3,
        referenceReps: 8,
        loadType: ExerciseLoadType.dumbbellPerHand,
        // Custom rack that skips 11, 12.5, 13 (only even dumbbells: 8, 10, 12, 14, 16)
        availableDumbbellsCsv: '8, 10, 12, 14, 16',
        configuredAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      final resolved = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'shoulder_press',
          name: 'Dumbbell Shoulder Press',
          sets: 3,
          targetReps: 8,
          baselineLoadPercent: 105, // 10.5 kg -> must pick 12 kg (not 12.5!)
          loadPerHand: true,
        ),
        baseline: baseline,
      );

      expect(resolved.isPerHand, isTrue);
      expect(resolved.resolvedTargetWeightKg, 12.0);
      expect(resolved.targetSummary, '3 × 8 — 12 kg per hand');
    });

    test('6. Machine load increments and assisted machine floor rounding', () {
      // Machine with 5 kg stack increments
      final latBaseline = ExerciseBaseline(
        exerciseId: 'lat_pulldown',
        workingWeightKg: 35,
        referenceSets: 3,
        referenceReps: 10,
        loadType: ExerciseLoadType.machine,
        machineIncrementKg: 5.0,
        configuredAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );
      final latResolved = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'lat_pulldown',
          name: 'Lat Pulldown',
          sets: 3,
          targetReps: 10,
          baselineLoadPercent: 105, // 36.75 kg -> rounds UP to 40 kg on 5 kg stack
        ),
        baseline: latBaseline,
      );
      expect(latResolved.resolvedTargetWeightKg, 40.0);

      // Different machine with 2.5 kg stack increments
      final rowBaseline = ExerciseBaseline(
        exerciseId: 'seated_cable_row',
        workingWeightKg: 35,
        referenceSets: 3,
        referenceReps: 10,
        loadType: ExerciseLoadType.machine,
        machineIncrementKg: 2.5,
        configuredAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );
      final rowResolved = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'seated_cable_row',
          name: 'Seated Cable Row',
          sets: 3,
          targetReps: 10,
          baselineLoadPercent: 105, // 36.75 kg -> rounds UP to 37.5 kg on 2.5 kg stack
        ),
        baseline: rowBaseline,
      );
      expect(rowResolved.resolvedTargetWeightKg, 37.5);

      // Assisted machine: baseline 20 kg, reduction 1.0 kg -> 19 kg raw -> rounds DOWN to 17.5 kg (never weakens requirement!)
      final assistBaseline = ExerciseBaseline(
        exerciseId: 'assisted_dip',
        workingWeightKg: 20,
        referenceSets: 2,
        referenceReps: 8,
        loadType: ExerciseLoadType.assistedMachine,
        machineIncrementKg: 2.5,
        configuredAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );
      final assistResolved = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'assisted_dip',
          name: 'Assisted Dips',
          sets: 2,
          targetReps: 8,
          assistanceReductionKg: 1.0,
        ),
        baseline: assistBaseline,
      );
      expect(assistResolved.resolvedTargetAssistanceKg, 17.5);
      expect(assistResolved.targetSummary, '2 × 8 — max 17.5 kg assist');
    });

    test('7. Weighted bodyweight exercises preserve added load separate from bodyweight and assistance', () {
      final resolved = GymWeightProgression.resolveExercise(
        const ExerciseTargetDefinition(
          id: 'weighted_dip',
          name: 'Weighted Dips',
          sets: 3,
          targetReps: 6,
          targetWeightKg: 10,
          loadDescription: '+10 kg',
        ),
      );

      expect(resolved.loadType, ExerciseLoadType.weightedBodyweight);
      expect(resolved.needsBaseline, isFalse);
      expect(resolved.resolvedTargetWeightKg, 10.0);
      expect(resolved.resolvedTargetAssistanceKg, isNull);
      expect(resolved.targetSummary, '3 × 6 — +10 kg added');
    });
  });

  group('Hybrid Gym Weight Progression — Persistence, Snapshots & Smart Skip Compatibility', () {
    late AppDatabase db;
    late BaselineRepository baselineRepo;
    late LevelRepository levelRepo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.initialize();
      baselineRepo = BaselineRepository(db);
      levelRepo = LevelRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('1. Independent baseline per exercise persists with date and reference metadata', () async {
      final t1 = DateTime(2026, 2, 1, 9);
      final t2 = DateTime(2026, 2, 10, 9);

      await baselineRepo.upsertBaseline(
        exerciseId: 'barbell_bench_press',
        workingWeightKg: 30,
        loadType: ExerciseLoadType.barbell,
        referenceSets: 3,
        referenceReps: 10,
        barWeightKg: 20,
        now: t1,
      );
      await baselineRepo.upsertBaseline(
        exerciseId: 'shoulder_press',
        workingWeightKg: 10,
        loadType: ExerciseLoadType.dumbbellPerHand,
        referenceSets: 3,
        referenceReps: 8,
        now: t1,
      );
      await baselineRepo.upsertBaseline(
        exerciseId: 'barbell_back_squat',
        workingWeightKg: 40,
        loadType: ExerciseLoadType.barbell,
        referenceSets: 3,
        referenceReps: 8,
        now: t1,
      );
      await baselineRepo.upsertBaseline(
        exerciseId: 'lat_pulldown',
        workingWeightKg: 35,
        loadType: ExerciseLoadType.machine,
        machineIncrementKg: 5,
        now: t1,
      );

      // Update bench press later — configuredAt must stay t1, updatedAt becomes t2.
      await baselineRepo.upsertBaseline(
        exerciseId: 'barbell_bench_press',
        workingWeightKg: 40,
        loadType: ExerciseLoadType.barbell,
        referenceSets: 3,
        referenceReps: 10,
        barWeightKg: 20,
        now: t2,
      );

      final map = await baselineRepo.getBaselineMap();
      expect(map.length, 4);
      expect(map['barbell_bench_press']!.workingWeightKg, 40);
      expect(map['barbell_bench_press']!.configuredAt, t1);
      expect(map['barbell_bench_press']!.updatedAt, t2);
      expect(map['shoulder_press']!.workingWeightKg, 10);
      expect(map['barbell_back_squat']!.workingWeightKg, 40);
      expect(map['lat_pulldown']!.workingWeightKg, 35);
    });

    test('8. Missing baseline throws MissingBaselineException and never invents weights', () async {
      const track = TrackDefinition(
        schemaVersion: 1,
        trackId: TrackIds.gymPush,
        trackName: 'Gym Push',
        category: 'gym',
        version: 3,
        sections: [
          SectionDefinition(
            id: 's1',
            title: 'Base',
            order: 1,
            levelStart: 1,
            levelEnd: 1,
          ),
        ],
        levels: [
          LevelDefinition(
            id: 'gp_01',
            number: 1,
            sectionId: 's1',
            title: 'Level 1',
            exercises: [
              ExerciseTargetDefinition(
                id: 'barbell_bench_press',
                name: 'Barbell Bench Press',
                sets: 3,
                targetReps: 8,
                baselineLoadPercent: 100,
              ),
            ],
          ),
        ],
      );
      await levelRepo.syncTrack(track);

      final resolved = GymWeightProgression.resolveLevel(
        track.levels.first,
        const {},
      );
      expect(resolved.hasAllRequiredBaselines, isFalse);
      expect(resolved.missingBaselineExercises.single.id, 'barbell_bench_press');
      expect(resolved.exercises.single.resolvedTargetWeightKg, isNull);
      expect(resolved.exercises.single.formattedLoadLabel, 'Set baseline');

      await expectLater(
        levelRepo.startLevelSession(track: track, level: track.levels.first),
        throwsA(isA<MissingBaselineException>()),
      );
    });

    test('9, 10 & 11. Snapshots preserve history across baseline changes and integrate with Smart Skipping', () async {
      const track = TrackDefinition(
        schemaVersion: 1,
        trackId: TrackIds.gymPush,
        trackName: 'Gym Push',
        category: 'gym',
        version: 3,
        sections: [
          SectionDefinition(
            id: 's1',
            title: 'Base',
            order: 1,
            levelStart: 1,
            levelEnd: 3,
          ),
        ],
        levels: [
          LevelDefinition(
            id: 'gp_01',
            number: 1,
            sectionId: 's1',
            title: 'Level 1',
            exercises: [
              ExerciseTargetDefinition(
                id: 'barbell_bench_press',
                name: 'Barbell Bench Press',
                sets: 3,
                targetReps: 8,
                baselineLoadPercent: 100,
              ),
            ],
          ),
          LevelDefinition(
            id: 'gp_02',
            number: 2,
            sectionId: 's1',
            title: 'Level 2',
            exercises: [
              ExerciseTargetDefinition(
                id: 'barbell_bench_press',
                name: 'Barbell Bench Press',
                sets: 3,
                targetReps: 8,
                baselineLoadPercent: 110, // 40 * 1.10 = 44 -> rounds UP to 45 kg
              ),
            ],
          ),
          LevelDefinition(
            id: 'gp_03',
            number: 3,
            sectionId: 's1',
            title: 'Level 3',
            exercises: [
              ExerciseTargetDefinition(
                id: 'barbell_bench_press',
                name: 'Barbell Bench Press',
                sets: 3,
                targetReps: 8,
                baselineLoadPercent: 125, // 40 * 1.25 = 50 kg
              ),
            ],
          ),
        ],
      );
      await levelRepo.syncTrack(track);

      // Configure baseline = 40 kg
      await baselineRepo.upsertBaseline(
        exerciseId: 'barbell_bench_press',
        workingWeightKg: 40,
        loadType: ExerciseLoadType.barbell,
        barWeightKg: 20,
      );

      // Start Level 1 -> snapshots targetWeightKg = 40.0 on SessionSets
      final sessionId = await levelRepo.startLevelSession(
        track: track,
        level: track.getLevelByNumber(1)!,
      );
      final initialSets = await db.select(db.sessionSets).get();
      expect(initialSets, hasLength(3));
      expect(initialSets.every((s) => s.targetWeightKg == 40.0), isTrue);

      // User lifts 45 kg x 8 on all 3 sets -> qualifies for Level 1 (40 kg) AND skips Level 2 (45 kg), stops at Level 3 (50 kg)!
      for (final s in initialSets) {
        await (db.update(db.sessionSets)..where((t) => t.id.equals(s.id)))
            .write(
              const SessionSetsCompanion(
                isCompleted: Value(true),
                reps: Value(8),
                weightKg: Value(45.0),
              ),
            );
      }
      await (db.update(db.workoutSessions)..where((s) => s.id.equals(sessionId)))
          .write(
            WorkoutSessionsCompanion(
              completedAt: Value(DateTime.now()),
              activeSlot: const Value(null),
            ),
          );

      final eval = await levelRepo.finalizeLevelAttempt(
        track: track,
        level: track.getLevelByNumber(1)!,
        sessionId: sessionId,
        isAbandoned: false,
      );
      expect(eval.isPassed, isTrue);
      expect(eval.autoSkippedLevelNumbers, [2]);
      expect(eval.nextUnlockedLevelNumber, 3);

      // Now user updates their bench press baseline to 60 kg!
      await baselineRepo.upsertBaseline(
        exerciseId: 'barbell_bench_press',
        workingWeightKg: 60,
        loadType: ExerciseLoadType.barbell,
        barWeightKg: 20,
      );

      // 1) Historical workout session retains its ORIGINAL 40.0 kg target snapshot!
      final historicSets = await db.select(db.sessionSets).get();
      expect(historicSets.every((s) => s.targetWeightKg == 40.0), isTrue);

      // 2) Completed / auto-skipped levels remain untouched!
      final p1 = (await levelRepo.getProgress(TrackIds.gymPush, 'gp_01'))!;
      final p2 = (await levelRepo.getProgress(TrackIds.gymPush, 'gp_02'))!;
      expect(p1.isPassed, isTrue);
      expect(p2.completionStatus, LevelCompletionStatus.autoSkipped);

      // 3) Future Level 3 session uses the NEW 60 kg baseline (60 * 1.25 = 75 kg)!
      final session3Id = await levelRepo.startLevelSession(
        track: track,
        level: track.getLevelByNumber(3)!,
      );
      final ex3 = await (db.select(db.sessionExercises)
            ..where((e) => e.sessionId.equals(session3Id)))
          .getSingle();
      final sets3 = await (db.select(db.sessionSets)
            ..where((s) => s.sessionExerciseId.equals(ex3.id)))
          .get();
      expect(sets3.every((s) => s.targetWeightKg == 75.0), isTrue);
    });

    test('12. All three V3 gym tracks have 0 duplicate adjacent levels and resolve concrete kg', () async {
      for (final trackId in TrackIds.gymTracks) {
        final raw = File(
          LevelAssetLoader.assetPathForTrack(trackId),
        ).readAsStringSync();
        final track = LevelJsonParser.parse(raw, requireComplete: true);
        expect(track.levels, hasLength(80));

        // Verify no consecutive levels have identical prescriptions.
        String? prevSignature;
        for (final level in track.levels) {
          final sig = level.exercises
              .map(
                (e) =>
                    '${e.id}:${e.sets}:${e.targetReps}:${e.targetHoldSeconds}:${e.baselineLoadPercent}:${e.targetWeightKg}:${e.assistanceReductionKg}:${e.perSide}',
              )
              .join('|');
          expect(
            sig == prevSignature,
            isFalse,
            reason: '$trackId Level ${level.number} duplicates Level ${level.number - 1}',
          );
          prevSignature = sig;
        }

        // Configure baselines for every weighted/assisted exercise in this track.
        final baselineExercises = GymWeightProgression.baselineExercisesForTrack(
          track,
        );
        expect(baselineExercises, isNotEmpty);

        final baselines = <String, ExerciseBaseline>{};
        for (final ex in baselineExercises) {
          final loadType = GymWeightProgression.inferLoadType(ex);
          baselines[ex.id] = ExerciseBaseline(
            exerciseId: ex.id,
            workingWeightKg: loadType == ExerciseLoadType.dumbbellPerHand
                ? 12.0
                : loadType == ExerciseLoadType.assistedMachine
                ? 20.0
                : 40.0,
            referenceSets: ex.sets,
            referenceReps: ex.targetReps ?? 8,
            loadType: loadType,
            configuredAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          );
        }

        // Every single level in all 80 levels resolves cleanly with concrete kg!
        for (final level in track.levels) {
          final resolved = GymWeightProgression.resolveLevel(level, baselines);
          expect(resolved.hasAllRequiredBaselines, isTrue);
          for (final ex in resolved.exercises) {
            if (ex.exercise.baselineLoadPercent != null) {
              expect(ex.resolvedTargetWeightKg, isNotNull);
              expect(ex.resolvedTargetWeightKg, greaterThan(0));
              expect(ex.targetSummary, contains('kg'));
              expect(ex.targetSummary, isNot(contains('% baseline')));
            }
          }
        }
      }
    });
  });

  group('Hybrid Gym Weight Progression — UI Display', () {
    testWidgets(
      'TrackDetailScreen displays concrete kg targets instead of % baseline when baselines are configured',
      (tester) async {
        const track = TrackDefinition(
          schemaVersion: 1,
          trackId: TrackIds.gymPush,
          trackName: 'Gym Push',
          category: 'gym',
          version: 3,
          sections: [
            SectionDefinition(
              id: 's1',
              title: 'Technique & Baseline',
              order: 1,
              levelStart: 1,
              levelEnd: 1,
            ),
          ],
          levels: [
            LevelDefinition(
              id: 'gp_01',
              number: 1,
              sectionId: 's1',
              title: 'Level 01 — Technique & Baseline',
              exercises: [
                ExerciseTargetDefinition(
                  id: 'barbell_bench_press',
                  name: 'Barbell Bench Press',
                  sets: 3,
                  targetReps: 10,
                  baselineLoadPercent: 100,
                  loadDescription: '100% baseline',
                ),
                ExerciseTargetDefinition(
                  id: 'shoulder_press',
                  name: 'Dumbbell Shoulder Press',
                  sets: 3,
                  targetReps: 8,
                  baselineLoadPercent: 100,
                  loadPerHand: true,
                  loadDescription: '100% baseline per hand',
                ),
              ],
            ),
          ],
        );

        final baselines = [
          ExerciseBaseline(
            exerciseId: 'barbell_bench_press',
            workingWeightKg: 30,
            referenceSets: 3,
            referenceReps: 10,
            loadType: ExerciseLoadType.barbell,
            configuredAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          ),
          ExerciseBaseline(
            exerciseId: 'shoulder_press',
            workingWeightKg: 10,
            referenceSets: 3,
            referenceReps: 8,
            loadType: ExerciseLoadType.dumbbellPerHand,
            configuredAt: DateTime(2026, 1, 1),
            updatedAt: DateTime(2026, 1, 1),
          ),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              trackLoaderProvider(TrackIds.gymPush).overrideWith(
                (ref) async => const TrackLoaded(track),
              ),
              trackProgressStreamProvider(TrackIds.gymPush).overrideWith(
                (ref) => Stream.value(const []),
              ),
              trackAttemptsStreamProvider(TrackIds.gymPush).overrideWith(
                (ref) => Stream.value(const []),
              ),
              exerciseBaselinesStreamProvider.overrideWith(
                (ref) => Stream.value(baselines),
              ),
            ],
            child: MaterialApp(
              theme: ThemeData.dark(),
              home: const TrackDetailScreen(trackId: TrackIds.gymPush),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Edit Baselines'), findsOneWidget);

        await tester.tap(find.text('Level 01 — Technique & Baseline'));
        await tester.pumpAndSettle();

        expect(find.text('3 × 10 — 30 kg'), findsOneWidget);
        expect(find.text('3 × 8 — 10 kg per hand'), findsOneWidget);
        expect(find.textContaining('% baseline'), findsNothing);
      },
    );
  });
}
