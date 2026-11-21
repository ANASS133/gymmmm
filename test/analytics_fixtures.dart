import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/history/data/training_archive.dart';

SessionSet loggedSet({
  int? reps,
  double? kg,
  double? assistance,
  int? hold,
  bool completed = true,
}) => SessionSet(
  id: 1,
  sessionExerciseId: 1,
  position: 0,
  reps: reps,
  weightKg: kg,
  assistanceKg: assistance,
  holdSeconds: hold,
  isCompleted: completed,
);

CompletedWorkout recordedWorkout({
  required int id,
  required DateTime date,
  required List<SessionSet> sets,
  String workoutName = 'Push',
  String exerciseName = 'Bench Press',
  String equipment = 'Barbell',
  String category = 'Strength',
  int identity = 1,
}) {
  final entry = id * 100;
  return CompletedWorkout(
    session: WorkoutSession(
      id: id,
      name: workoutName,
      startedAt: date,
      completedAt: date,
      notes: '',
    ),
    exercises: [
      SessionExercise(
        id: entry,
        sessionId: id,
        exerciseId: identity,
        historyKey: identity,
        name: exerciseName,
        equipment: equipment,
        category: category,
        notes: '',
        position: 0,
      ),
    ],
    sets: [
      for (var i = 0; i < sets.length; i++)
        sets[i].copyWith(
          id: id * 1000 + i,
          sessionExerciseId: entry,
          position: i,
        ),
    ],
  );
}

TrainingArchive archiveOf(List<CompletedWorkout> workouts) => TrainingArchive(
  [...workouts]..sort((a, b) {
    final date = b.session.completedAt!.compareTo(a.session.completedAt!);
    return date != 0 ? date : b.session.id.compareTo(a.session.id);
  }),
);
