import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';

enum SetEvaluationStatus { pending, passed, failed }

/// Returns true for bodyweight or band-assisted calisthenics variations (such as
/// Foot-assisted Pull-ups, Band-assisted Pull-ups, Assisted Muscle-up Transitions,
/// and Assisted Bar Muscle-ups) where assistance is not a measurable machine
/// counterweight in kilograms.
bool isBodyweightAssistedExercise(SessionExercise exercise) {
  final text = '${exercise.masteryExerciseId ?? ''} ${exercise.name}'
      .toLowerCase();
  return text.contains('foot_assisted') ||
      text.contains('foot-assisted') ||
      text.contains('foot assisted') ||
      text.contains('band_assisted') ||
      text.contains('band-assisted') ||
      text.contains('band assisted') ||
      text.contains('muscleup_transition_assisted') ||
      text.contains('assisted_muscleup') ||
      text.contains('assisted muscle-up') ||
      text.contains('assisted bar muscle-up');
}

bool usesDumbbells(SessionExercise exercise) =>
    !isBodyweightAssistedExercise(exercise) &&
    ExerciseIdentity.perHand(exercise);

bool usesAssistance(SessionExercise exercise, SessionSet set) {
  if (isBodyweightAssistedExercise(exercise)) return false;
  return set.targetAssistanceKg != null ||
      exercise.equipment.toLowerCase().contains('assisted machine') ||
      RegExp(
        r'\bassisted\s+(pull-?up|dip)s?\b',
        caseSensitive: false,
      ).hasMatch(exercise.name);
}

bool usesHold(SessionExercise exercise, SessionSet set) =>
    set.targetHoldSeconds != null ||
    (set.targetReps == null &&
        RegExp(
          r'plank|hold|l-sit|handstand|planche|front lever|back lever',
          caseSensitive: false,
        ).hasMatch(exercise.name));

bool usesExternalLoad(SessionExercise exercise) =>
    !isBodyweightAssistedExercise(exercise) &&
    RegExp(
      r'barbell|dumbbell|cable|machine|kettlebell|smith|weighted vest',
      caseSensitive: false,
    ).hasMatch(exercise.equipment);

bool isUnilateralExercise(SessionExercise exercise) {
  if (exercise.notes.contains('[PER_SIDE]')) return true;
  final lower = '${exercise.masteryExerciseId ?? ''} ${exercise.name}'
      .toLowerCase();
  return RegExp(
    r'side_plank|side plank|archer|one_arm|one-arm|single_arm|single-arm|single_leg|single-leg|pistol|bulgarian|split_squat|split squat|unilateral|per side',
  ).hasMatch(lower);
}

/// Formats a 0-based set index for display:
/// - Unilateral exercises with paired sets: `'Set 1 — Left'`, `'Set 1 — Right'`, etc.
/// - Bilateral exercises: `'Set 1'`, `'Set 2'`, etc.
String formatSetLabel(
  SessionExercise exercise,
  int zeroBasedIndex, {
  int? totalSets,
}) {
  final unilateral =
      isUnilateralExercise(exercise) && (totalSets == null || totalSets.isEven);
  if (!unilateral) {
    return 'Set ${zeroBasedIndex + 1}';
  }
  final setNum = (zeroBasedIndex ~/ 2) + 1;
  final side = (zeroBasedIndex % 2 == 0) ? 'Left' : 'Right';
  return 'Set $setNum — $side';
}

bool requiresRepsInput(SessionExercise exercise, SessionSet set) =>
    set.targetReps != null ||
    (!usesHold(exercise, set) && set.targetHoldSeconds == null);

bool requiresHoldInput(SessionExercise exercise, SessionSet set) =>
    set.targetHoldSeconds != null || usesHold(exercise, set);

bool requiresWeightInput(SessionExercise exercise, SessionSet set) =>
    !isBodyweightAssistedExercise(exercise) &&
    (set.targetWeightKg != null ||
        (!usesAssistance(exercise, set) && usesExternalLoad(exercise)));

bool requiresAssistanceInput(SessionExercise exercise, SessionSet set) =>
    !isBodyweightAssistedExercise(exercise) &&
    (set.targetAssistanceKg != null || usesAssistance(exercise, set));

/// Returns true only when all required actual performance fields for [set]
/// have been explicitly entered by the user (non-null, including explicit 0).
/// Untouched or cleared fields remain `null` and return `false` (Pending).
bool hasRequiredSetInputs(SessionExercise exercise, SessionSet set) {
  final hasAnyEntered =
      set.reps != null ||
      set.holdSeconds != null ||
      set.weightKg != null ||
      set.assistanceKg != null;
  if (!hasAnyEntered) return false;

  if (requiresHoldInput(exercise, set)) {
    if (set.holdSeconds == null || set.holdSeconds! < 0) return false;
  }
  if (requiresRepsInput(exercise, set)) {
    if (set.reps == null || set.reps! < 0) return false;
  }
  if (requiresAssistanceInput(exercise, set)) {
    if (set.assistanceKg == null || set.assistanceKg! < 0) return false;
  }
  if (requiresWeightInput(exercise, set)) {
    if (set.weightKg == null || set.weightKg! < 0) return false;
  }
  return true;
}

/// Evaluates an entered set against its prescribed target requirements:
/// - [SetEvaluationStatus.pending] when required inputs are untouched or empty (`null`).
/// - [SetEvaluationStatus.passed] when all required inputs meet or exceed targets.
/// - [SetEvaluationStatus.failed] when all required inputs are present (including
///   explicitly entered `0`) but do not satisfy targets.
SetEvaluationStatus evaluateSetPerformance(
  SessionExercise exercise,
  SessionSet set,
) {
  if (!hasRequiredSetInputs(exercise, set)) {
    return SetEvaluationStatus.pending;
  }

  if (requiresRepsInput(exercise, set)) {
    final reps = set.reps ?? 0;
    if (reps <= 0 || (set.targetReps != null && reps < set.targetReps!)) {
      return SetEvaluationStatus.failed;
    }
  }

  if (requiresHoldInput(exercise, set)) {
    final hold = set.holdSeconds ?? 0;
    if (hold <= 0 ||
        (set.targetHoldSeconds != null && hold < set.targetHoldSeconds!)) {
      return SetEvaluationStatus.failed;
    }
  }

  if (requiresWeightInput(exercise, set)) {
    final weight = set.weightKg ?? 0;
    if (weight < 0) return SetEvaluationStatus.failed;
    if (set.targetWeightKg != null && set.targetWeightKg! > 0) {
      if (weight < set.targetWeightKg!) return SetEvaluationStatus.failed;
    } else if (usesExternalLoad(exercise) && weight <= 0) {
      return SetEvaluationStatus.failed;
    }
  }

  if (requiresAssistanceInput(exercise, set)) {
    final assist = set.assistanceKg;
    if (assist == null ||
        assist < 0 ||
        (set.targetAssistanceKg != null && assist > set.targetAssistanceKg!)) {
      return SetEvaluationStatus.failed;
    }
  }

  return SetEvaluationStatus.passed;
}

void validateCompletedSet(SessionExercise exercise, SessionSet set) {
  if (exercise.category.toLowerCase() == 'cardio') return;
  if (usesHold(exercise, set)) {
    if (set.holdSeconds == null || set.holdSeconds! < 0) {
      throw StateError('Enter manual hold seconds before completing this set.');
    }
    return;
  }
  final assisted = usesAssistance(exercise, set);
  final weighted = usesExternalLoad(exercise);
  if ((set.reps == null || set.reps! < 0) &&
      (weighted || assisted || (set.holdSeconds ?? 0) <= 0)) {
    throw StateError('Enter repetitions before completing this set.');
  }
  if (assisted && set.assistanceKg == null) {
    throw StateError('Enter assistance in kilograms (0 for unassisted).');
  }
  if (weighted && !assisted && set.weightKg == null) {
    throw StateError('Enter the actual weight in kilograms (0 for unloaded).');
  }
}
