import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/program/data/program_repository.dart';

Future<({int templateId, int weightedId, int holdId})> createWorkoutTemplate(
  AppDatabase db,
) async {
  final repo = ProgramRepository(db);
  final templateId = await repo.saveTemplate(name: 'Test training');
  final weightedId = await repo.saveExercise(
    name: 'Dumbbell Press',
    muscles: 'Chest',
    equipment: 'Dumbbells',
    type: 'Strength',
  );
  final holdId = await repo.saveExercise(
    name: 'L-sit',
    muscles: 'Core',
    equipment: 'Parallettes',
    type: 'Skill',
  );
  final weightedEntry = await repo.addExercise(templateId, weightedId);
  final holdEntry = await repo.addExercise(templateId, holdId);
  final snapshot = await repo.load();
  await repo.saveSet(
    id: snapshot.setsFor(weightedEntry).single.id,
    entryId: weightedEntry,
    reps: 6,
    repsMax: 10,
    weightKg: 15,
  );
  await repo.saveSet(
    id: snapshot.setsFor(holdEntry).single.id,
    entryId: holdEntry,
    holdSeconds: 20,
  );
  return (templateId: templateId, weightedId: weightedId, holdId: holdId);
}

Future<void> removePhase3Columns(AppDatabase db) async {
  await db.customStatement('DROP INDEX one_active_workout');
  await db.customStatement(
    'ALTER TABLE workout_sessions DROP COLUMN active_slot',
  );
  await db.customStatement(
    'ALTER TABLE session_exercises DROP COLUMN history_key',
  );
  for (final column in [
    'target_reps',
    'target_reps_max',
    'target_weight_kg',
    'target_assistance_kg',
    'target_hold_seconds',
  ]) {
    await db.customStatement('ALTER TABLE session_sets DROP COLUMN $column');
  }
  await db.customStatement('ALTER TABLE session_exercises DROP COLUMN notes');
  await db.customStatement('ALTER TABLE session_sets DROP COLUMN rpe');
  await db.customStatement('ALTER TABLE session_sets DROP COLUMN rir');
  await db.customStatement(
    'ALTER TABLE progress_photos DROP COLUMN image_data',
  );
  await db.customStatement('ALTER TABLE progress_photos DROP COLUMN mime_type');
}
