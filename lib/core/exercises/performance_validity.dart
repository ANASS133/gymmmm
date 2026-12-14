import '../database/app_database.dart';
import '../../features/workout/data/workout_exercise_rules.dart';

bool isValidRecordedSet(SessionExercise exercise, SessionSet set) =>
    set.isCompleted &&
    hasRequiredSetInputs(exercise, set) &&
    [
      set.reps,
      set.holdSeconds,
      set.weightKg,
      set.assistanceKg,
    ].every((value) => value == null || (value.isFinite && value >= 0));
