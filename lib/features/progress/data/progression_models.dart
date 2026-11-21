import '../../history/data/training_archive.dart';

class ProgressionExerciseDef {
  const ProgressionExerciseDef({
    required this.name,
    required this.targetDescription,
    required this.aliases,
    this.targetSets = 3,
    this.targetReps,
    this.targetHoldSeconds,
    this.targetWeightKg,
  });

  final String name;
  final String targetDescription;
  final List<String> aliases;
  final int targetSets;
  final int? targetReps;
  final int? targetHoldSeconds;
  final double? targetWeightKg;

  bool matchesName(String exerciseName) {
    final clean = _normalize(exerciseName);
    if (clean == _normalize(name)) return true;
    for (final alias in aliases) {
      if (clean == _normalize(alias)) return true;
    }
    return false;
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll('-', ' ').replaceAll('_', ' ').trim();
}

class ProgressionSectionDef {
  const ProgressionSectionDef({
    required this.title,
    required this.subtitle,
    required this.exercises,
  });

  final String title;
  final String subtitle;
  final List<ProgressionExerciseDef> exercises;
}

class ProgressionCategoryDef {
  const ProgressionCategoryDef({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<ProgressionSectionDef> sections;
}

class ProgressionExerciseStatus {
  const ProgressionExerciseStatus({
    required this.def,
    required this.isCompleted,
    required this.bestPerformance,
    required this.lastPracticed,
  });

  final ProgressionExerciseDef def;
  final bool isCompleted;
  final String bestPerformance;
  final DateTime? lastPracticed;

  String get lastPracticedLabel =>
      lastPracticed == null ? 'Never' : trainingDateLabel(lastPracticed!);
}

class ProgressionSectionStatus {
  const ProgressionSectionStatus({
    required this.index,
    required this.def,
    required this.exercises,
    required this.isUnlocked,
    required this.isCompleted,
  });

  final int index;
  final ProgressionSectionDef def;
  final List<ProgressionExerciseStatus> exercises;
  final bool isUnlocked;
  final bool isCompleted;

  double get progressFraction => exercises.isEmpty
      ? 0.0
      : exercises.where((e) => e.isCompleted).length / exercises.length;

  int get completedCount => exercises.where((e) => e.isCompleted).length;
}

class ProgressionCategoryStatus {
  const ProgressionCategoryStatus({required this.def, required this.sections});

  final ProgressionCategoryDef def;
  final List<ProgressionSectionStatus> sections;

  int get completedSectionsCount => sections.where((s) => s.isCompleted).length;

  double get overallProgressFraction =>
      sections.isEmpty ? 0.0 : completedSectionsCount / sections.length;
}

const pushUpProgressionDef = ProgressionCategoryDef(
  id: 'pushup_mastery',
  title: 'Push-up Mastery',
  subtitle: 'Calisthenics horizontal pushing progression from wall to weighted',
  sections: [
    ProgressionSectionDef(
      title: 'Section 1: Beginner 1',
      subtitle: 'Build shoulder stability and baseline pushing strength',
      exercises: [
        ProgressionExerciseDef(
          name: 'Wall Push-ups',
          targetDescription: '3 sets of 10 reps',
          aliases: [
            'wall push up',
            'wall pushups',
            'wall pushup',
            'wall push ups',
          ],
          targetSets: 3,
          targetReps: 10,
        ),
        ProgressionExerciseDef(
          name: 'Incline Push-ups',
          targetDescription: '3 sets of 10 reps',
          aliases: [
            'incline push up',
            'incline pushups',
            'incline pushup',
            'incline push ups',
          ],
          targetSets: 3,
          targetReps: 10,
        ),
      ],
    ),
    ProgressionSectionDef(
      title: 'Section 2: Beginner 2',
      subtitle: 'Master the eccentric phase and full standard range of motion',
      exercises: [
        ProgressionExerciseDef(
          name: 'Negative Push-ups',
          targetDescription: '3 sets of 8 reps',
          aliases: [
            'negative push up',
            'negative pushups',
            'eccentric push up',
            'negative push ups',
          ],
          targetSets: 3,
          targetReps: 8,
        ),
        ProgressionExerciseDef(
          name: 'Standard Push-ups',
          targetDescription: '3 sets of 12 reps',
          aliases: [
            'push up',
            'push ups',
            'standard push up',
            'standard pushups',
            'pushup',
            'pushups',
          ],
          targetSets: 3,
          targetReps: 12,
        ),
      ],
    ),
    ProgressionSectionDef(
      title: 'Section 3: Intermediate',
      subtitle:
          'Leverage angles and hand placements to overload chest and triceps',
      exercises: [
        ProgressionExerciseDef(
          name: 'Wide Push-ups',
          targetDescription: '3 sets of 10 reps',
          aliases: [
            'wide push up',
            'wide pushups',
            'wide grip push up',
            'wide grip push ups',
          ],
          targetSets: 3,
          targetReps: 10,
        ),
        ProgressionExerciseDef(
          name: 'Close-grip Push-ups',
          targetDescription: '3 sets of 10 reps',
          aliases: [
            'close grip push up',
            'close grip pushups',
            'narrow push up',
            'narrow push ups',
          ],
          targetSets: 3,
          targetReps: 10,
        ),
        ProgressionExerciseDef(
          name: 'Diamond Push-ups',
          targetDescription: '3 sets of 8 reps',
          aliases: ['diamond push up', 'diamond pushups', 'diamond push ups'],
          targetSets: 3,
          targetReps: 8,
        ),
        ProgressionExerciseDef(
          name: 'Decline Push-ups',
          targetDescription: '3 sets of 10 reps',
          aliases: ['decline push up', 'decline pushups', 'decline push ups'],
          targetSets: 3,
          targetReps: 10,
        ),
      ],
    ),
    ProgressionSectionDef(
      title: 'Section 4: Advanced',
      subtitle:
          'Elite unilateral control, power output, and added external load',
      exercises: [
        ProgressionExerciseDef(
          name: 'Archer Push-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: ['archer push up', 'archer pushups', 'archer push ups'],
          targetSets: 3,
          targetReps: 6,
        ),
        ProgressionExerciseDef(
          name: 'Explosive Push-ups',
          targetDescription: '3 sets of 8 reps',
          aliases: [
            'explosive push up',
            'explosive pushups',
            'explosive push ups',
          ],
          targetSets: 3,
          targetReps: 8,
        ),
        ProgressionExerciseDef(
          name: 'Clap Push-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: [
            'clap push up',
            'clap pushups',
            'clap push ups',
            'clapping push up',
          ],
          targetSets: 3,
          targetReps: 6,
        ),
        ProgressionExerciseDef(
          name: 'Weighted Push-ups',
          targetDescription: '3 sets of 8 reps',
          aliases: [
            'weighted push up',
            'weighted pushups',
            'weighted push ups',
          ],
          targetSets: 3,
          targetReps: 8,
          targetWeightKg: 0.1,
        ),
      ],
    ),
  ],
);

const pullUpProgressionDef = ProgressionCategoryDef(
  id: 'pullup_mastery',
  title: 'Pull-up Mastery',
  subtitle: 'Vertical pulling progression from grip foundation to strict and weighted reps',
  sections: [
    ProgressionSectionDef(
      title: 'Section 1: Foundation',
      subtitle:
          'Establish grip strength, hanging endurance, and scapular control',
      exercises: [
        ProgressionExerciseDef(
          name: 'Dead Hang',
          targetDescription: '30 seconds',
          aliases: ['dead hang', 'dead hangs', 'passive hang', 'bar hang'],
          targetSets: 1,
          targetHoldSeconds: 30,
        ),
        ProgressionExerciseDef(
          name: 'Scapular Pull-ups',
          targetDescription: '3 sets of 8 reps',
          aliases: [
            'scapular pull up',
            'scapular pullups',
            'scap pull up',
            'scapular pull ups',
          ],
          targetSets: 3,
          targetReps: 8,
        ),
      ],
    ),
    ProgressionSectionDef(
      title: 'Section 2: Assisted Stage',
      subtitle: 'Develop eccentric strength and full-range pulling mechanics',
      exercises: [
        ProgressionExerciseDef(
          name: 'Assisted Pull-ups',
          targetDescription: '3 sets of 8 reps',
          aliases: [
            'assisted pull up',
            'assisted pullups',
            'band assisted pull up',
            'machine assisted pull up',
          ],
          targetSets: 3,
          targetReps: 8,
        ),
        ProgressionExerciseDef(
          name: 'Negative Pull-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: [
            'negative pull up',
            'negative pullups',
            'eccentric pull up',
            'negative pull ups',
          ],
          targetSets: 3,
          targetReps: 6,
        ),
      ],
    ),
    ProgressionSectionDef(
      title: 'Section 3: Strict Stage',
      subtitle: 'Full strict bodyweight repetitions across grip variations',
      exercises: [
        ProgressionExerciseDef(
          name: 'Strict Pull-ups',
          targetDescription: '3 sets of 5 reps',
          aliases: [
            'pull up',
            'pull ups',
            'strict pull up',
            'strict pullups',
            'strict pull ups',
          ],
          targetSets: 3,
          targetReps: 5,
        ),
        ProgressionExerciseDef(
          name: 'Chin-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: ['chin up', 'chin ups', 'chinups'],
          targetSets: 3,
          targetReps: 6,
        ),
        ProgressionExerciseDef(
          name: 'Neutral-grip Pull-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: [
            'neutral grip pull up',
            'neutral grip pullups',
            'neutral pull up',
          ],
          targetSets: 3,
          targetReps: 6,
        ),
        ProgressionExerciseDef(
          name: 'Close-grip Pull-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: [
            'close grip pull up',
            'close grip pullups',
            'narrow pull up',
          ],
          targetSets: 3,
          targetReps: 6,
        ),
      ],
    ),
    ProgressionSectionDef(
      title: 'Section 4: Advanced',
      subtitle:
          'Elite vertical pulling power, range of motion, and loaded strength',
      exercises: [
        ProgressionExerciseDef(
          name: 'Wide-grip Pull-ups',
          targetDescription: '3 sets of 6 reps',
          aliases: [
            'wide grip pull up',
            'wide grip pullups',
            'wide pull up',
            'wide pull ups',
          ],
          targetSets: 3,
          targetReps: 6,
        ),
        ProgressionExerciseDef(
          name: 'Chest-to-bar Pull-ups',
          targetDescription: '3 sets of 5 reps',
          aliases: [
            'chest to bar pull up',
            'chest to bar pullups',
            'chest to bar',
          ],
          targetSets: 3,
          targetReps: 5,
        ),
        ProgressionExerciseDef(
          name: 'Weighted Pull-ups',
          targetDescription: '3 sets of 5 reps',
          aliases: [
            'weighted pull up',
            'weighted pullups',
            'weighted pull ups',
          ],
          targetSets: 3,
          targetReps: 5,
          targetWeightKg: 0.1,
        ),
        ProgressionExerciseDef(
          name: 'Archer Pull-ups',
          targetDescription: '3 sets of 4 reps',
          aliases: ['archer pull up', 'archer pullups', 'archer pull ups'],
          targetSets: 3,
          targetReps: 4,
        ),
      ],
    ),
  ],
);

ProgressionExerciseStatus evaluateExerciseStatus(
  ProgressionExerciseDef def,
  TrainingArchive archive,
) {
  bool completed = false;
  DateTime? latestDate;
  int bestReps = 0;
  int bestHoldSeconds = 0;
  double bestWeightKg = 0;
  int maxQualifyingSetsInSession = 0;

  for (final workout in archive.workouts) {
    for (final exercise in workout.exercises) {
      final isWeightedTarget = def.targetWeightKg != null;
      final nameMatches = def.matchesName(exercise.name);

      // Support "Push-up" or "Pull-up" with logged weightKg for weighted variations
      final isMatch =
          nameMatches ||
          (isWeightedTarget &&
              (def.matchesName('Push-up') &&
                      exercise.name.toLowerCase().contains('push') ||
                  def.matchesName('Pull-up') &&
                      exercise.name.toLowerCase().contains('pull')));

      if (!isMatch) continue;

      final sets = workout
          .setsFor(exercise.id)
          .where((s) => s.isCompleted)
          .toList();
      if (sets.isEmpty) continue;

      final workoutDate = workout.session.completedAt;
      if (workoutDate != null) {
        if (latestDate == null || workoutDate.isAfter(latestDate)) {
          latestDate = workoutDate;
        }
      }

      int qualifyingSetsThisSession = 0;

      for (final s in sets) {
        final reps = s.reps ?? 0;
        final hold = s.holdSeconds ?? 0;
        final weight = s.weightKg ?? 0.0;

        if (reps > bestReps) bestReps = reps;
        if (hold > bestHoldSeconds) bestHoldSeconds = hold;
        if (weight > bestWeightKg) bestWeightKg = weight;

        // Check if this set satisfies requirements
        bool setQualifies = true;
        if (def.targetHoldSeconds != null && hold < def.targetHoldSeconds!) {
          setQualifies = false;
        }
        if (def.targetReps != null && reps < def.targetReps!) {
          setQualifies = false;
        }
        if (def.targetWeightKg != null && weight < def.targetWeightKg!) {
          setQualifies = false;
        }

        if (setQualifies) {
          qualifyingSetsThisSession++;
        }
      }

      if (qualifyingSetsThisSession > maxQualifyingSetsInSession) {
        maxQualifyingSetsInSession = qualifyingSetsThisSession;
      }

      if (qualifyingSetsThisSession >= def.targetSets) {
        completed = true;
      }
    }
  }

  String bestDesc = 'None logged';
  if (def.targetHoldSeconds != null && bestHoldSeconds > 0) {
    bestDesc = '${bestHoldSeconds}s hold';
  } else if (def.targetWeightKg != null && bestWeightKg > 0) {
    final weightStr = bestWeightKg == bestWeightKg.roundToDouble()
        ? bestWeightKg.toInt().toString()
        : bestWeightKg.toString();
    bestDesc = '+$weightStr kg ($bestReps reps)';
  } else if (bestReps > 0) {
    if (maxQualifyingSetsInSession > 1) {
      bestDesc = '$maxQualifyingSetsInSession sets (max $bestReps reps)';
    } else {
      bestDesc = '$bestReps reps';
    }
  }

  return ProgressionExerciseStatus(
    def: def,
    isCompleted: completed,
    bestPerformance: bestDesc,
    lastPracticed: latestDate,
  );
}

ProgressionCategoryStatus evaluateCategoryProgression(
  ProgressionCategoryDef def,
  TrainingArchive archive,
) {
  final sectionStatuses = <ProgressionSectionStatus>[];
  bool previousCompleted = true; // Section 1 is unlocked by default

  for (int i = 0; i < def.sections.length; i++) {
    final sectionDef = def.sections[i];
    final isUnlocked = i == 0 ? true : previousCompleted;

    final exerciseStatuses = sectionDef.exercises
        .map((e) => evaluateExerciseStatus(e, archive))
        .toList();

    // Section is completed only if unlocked and all its exercises are completed
    final allExercisesDone = exerciseStatuses.every((e) => e.isCompleted);
    final isCompleted = isUnlocked && allExercisesDone;

    sectionStatuses.add(
      ProgressionSectionStatus(
        index: i,
        def: sectionDef,
        exercises: exerciseStatuses,
        isUnlocked: isUnlocked,
        isCompleted: isCompleted,
      ),
    );

    previousCompleted = isCompleted;
  }

  return ProgressionCategoryStatus(def: def, sections: sectionStatuses);
}
