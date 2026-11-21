import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'gym_weight_progression.dart';

class BaselineRepository {
  BaselineRepository(this.db);
  final AppDatabase db;

  Stream<List<ExerciseBaseline>> watchAll() =>
      (db.select(db.exerciseBaselines)
            ..orderBy([(b) => OrderingTerm.asc(b.exerciseId)]))
          .watch();

  Future<Map<String, ExerciseBaseline>> getBaselineMap() async {
    final rows = await db.select(db.exerciseBaselines).get();
    return {for (final row in rows) row.exerciseId: row};
  }

  Future<ExerciseBaseline?> getBaseline(String exerciseId) =>
      (db.select(db.exerciseBaselines)
            ..where((b) => b.exerciseId.equals(exerciseId)))
          .getSingleOrNull();

  /// Creates or updates a user's baseline for a specific exercise.
  /// Preserves the original [configuredAt] date when updating, and never
  /// modifies historical workouts or completed levels.
  Future<void> upsertBaseline({
    required String exerciseId,
    required double workingWeightKg,
    required String loadType,
    int referenceSets = 3,
    int referenceReps = 8,
    double? barWeightKg,
    String? availablePlatesCsv,
    String? availableDumbbellsCsv,
    double? machineIncrementKg,
    DateTime? now,
  }) => db.transaction(() async {
    final trimmedId = exerciseId.trim();
    if (trimmedId.isEmpty) {
      throw ArgumentError('Exercise ID cannot be empty.');
    }
    if (!workingWeightKg.isFinite || workingWeightKg < 0) {
      throw ArgumentError('Working weight must be a finite, nonnegative number.');
    }
    if (loadType != ExerciseLoadType.assistedMachine && workingWeightKg <= 0) {
      throw ArgumentError('Working weight must be greater than 0 kg.');
    }
    if (referenceSets <= 0 || referenceReps <= 0) {
      throw ArgumentError('Reference sets and reps must be positive.');
    }
    if (barWeightKg != null && (!barWeightKg.isFinite || barWeightKg <= 0)) {
      throw ArgumentError('Bar weight must be greater than 0 kg.');
    }
    if (machineIncrementKg != null &&
        (!machineIncrementKg.isFinite || machineIncrementKg <= 0)) {
      throw ArgumentError('Machine increment must be greater than 0 kg.');
    }

    final timestamp = now ?? DateTime.now();
    final existing = await getBaseline(trimmedId);

    if (existing == null) {
      await db
          .into(db.exerciseBaselines)
          .insert(
            ExerciseBaselinesCompanion.insert(
              exerciseId: trimmedId,
              workingWeightKg: workingWeightKg,
              referenceSets: Value(referenceSets),
              referenceReps: Value(referenceReps),
              loadType: loadType,
              barWeightKg: Value(barWeightKg),
              availablePlatesCsv: Value(availablePlatesCsv),
              availableDumbbellsCsv: Value(availableDumbbellsCsv),
              machineIncrementKg: Value(machineIncrementKg),
              configuredAt: timestamp,
              updatedAt: timestamp,
            ),
          );
    } else {
      await (db.update(db.exerciseBaselines)
            ..where((b) => b.exerciseId.equals(trimmedId)))
          .write(
            ExerciseBaselinesCompanion(
              workingWeightKg: Value(workingWeightKg),
              referenceSets: Value(referenceSets),
              referenceReps: Value(referenceReps),
              loadType: Value(loadType),
              barWeightKg: Value(barWeightKg),
              availablePlatesCsv: Value(availablePlatesCsv),
              availableDumbbellsCsv: Value(availableDumbbellsCsv),
              machineIncrementKg: Value(machineIncrementKg),
              updatedAt: Value(timestamp),
            ),
          );
    }
  });

  Future<void> deleteBaseline(String exerciseId) =>
      (db.delete(db.exerciseBaselines)
            ..where((b) => b.exerciseId.equals(exerciseId)))
          .go();
}
