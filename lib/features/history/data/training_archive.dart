import '../../../core/database/app_database.dart';
import '../../levels/data/level_models.dart';
import '../../workout/data/workout_exercise_rules.dart';
import '../../workout/data/workout_repository.dart';

DateTime trainingDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

String trainingDateLabel(DateTime value) {
  final local = value.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

String exerciseHistoryKey(SessionExercise exercise) {
  final id = exercise.historyKey ?? exercise.exerciseId;
  final identity = id == null
      ? 'legacy:${exercise.name.toLowerCase()}'
      : 'id:$id';
  // Different equipment conventions (especially per-dumbbell loads) never mix.
  return '$identity/${exercise.equipment.toLowerCase()}/${exercise.category.toLowerCase()}';
}

enum WorkoutHistoryStatus {
  passed,
  failed,
  incomplete,
  completed;

  String get label => switch (this) {
    WorkoutHistoryStatus.passed => 'Passed',
    WorkoutHistoryStatus.failed => 'Failed',
    WorkoutHistoryStatus.incomplete => 'Incomplete',
    WorkoutHistoryStatus.completed => 'Completed',
  };
}

enum HistoryFilter {
  all('All'),
  gym('Gym'),
  home('Home'),
  passed('Passed'),
  failed('Failed');

  const HistoryFilter(this.label);
  final String label;
}

/// Evaluates a historical [SessionSet] against its snapshotted target requirements,
/// explicitly distinguishing missing (`null`) performance from recorded zero (`0`)
/// performance.
SetEvaluationStatus evaluateHistoricalSet(
  SessionExercise exercise,
  SessionSet set,
) {
  final hasAnyValue =
      set.reps != null ||
      set.weightKg != null ||
      set.assistanceKg != null ||
      set.holdSeconds != null ||
      set.isCompleted;
  if (!hasAnyValue) return SetEvaluationStatus.pending;

  final needHold = requiresHoldInput(exercise, set);
  final needReps = requiresRepsInput(exercise, set);
  final needWeight = requiresWeightInput(exercise, set);
  final needAssist = requiresAssistanceInput(exercise, set);

  // If any required input was never entered (null), the set is Pending.
  if (needHold && set.holdSeconds == null) return SetEvaluationStatus.pending;
  if (needReps && set.reps == null) return SetEvaluationStatus.pending;
  if (needWeight && set.weightKg == null) return SetEvaluationStatus.pending;
  if (needAssist && set.assistanceKg == null) {
    return SetEvaluationStatus.pending;
  }

  // All required fields were entered (including explicit 0). Now evaluate pass/fail.
  if (needHold) {
    final hold = set.holdSeconds ?? 0;
    if (hold <= 0) return SetEvaluationStatus.failed;
    if (set.targetHoldSeconds != null && hold < set.targetHoldSeconds!) {
      return SetEvaluationStatus.failed;
    }
  }

  if (needReps) {
    final reps = set.reps ?? 0;
    if (reps <= 0) return SetEvaluationStatus.failed;
    if (set.targetReps != null && reps < set.targetReps!) {
      return SetEvaluationStatus.failed;
    }
  }

  if (needWeight) {
    final weight = set.weightKg ?? 0;
    if (weight < 0) return SetEvaluationStatus.failed;
    if (set.targetWeightKg != null && set.targetWeightKg! > 0) {
      if (weight < set.targetWeightKg!) return SetEvaluationStatus.failed;
    } else if (usesExternalLoad(exercise) && weight <= 0) {
      return SetEvaluationStatus.failed;
    }
  }

  if (needAssist) {
    final assist = set.assistanceKg ?? 0;
    if (assist < 0) return SetEvaluationStatus.failed;
    if (set.targetAssistanceKg != null && assist > set.targetAssistanceKg!) {
      return SetEvaluationStatus.failed;
    }
  }

  return SetEvaluationStatus.passed;
}

String trackDisplayLabel(String trackId) => switch (trackId) {
  TrackIds.gymPush => 'Gym Push',
  TrackIds.gymPull => 'Gym Pull',
  TrackIds.gymLegs => 'Gym Legs',
  TrackIds.homePushups => 'Home Push-ups',
  TrackIds.homePullups => 'Home Pull-ups',
  _ => TrackIds.defaultName(trackId),
};

class CompletedWorkout {
  const CompletedWorkout({
    required this.session,
    required this.exercises,
    required this.sets,
    this.attempt,
    this.autoSkippedLevels = const [],
  });

  final WorkoutSession session;
  final List<SessionExercise> exercises;
  final List<SessionSet> sets;
  final LevelAttempt? attempt;
  final List<LevelProgressRecord> autoSkippedLevels;

  DateTime get effectiveDate => session.completedAt ?? session.startedAt;
  DateTime get day => trainingDay(effectiveDate);
  bool get isFinished => session.completedAt != null;
  int get completedCount => sets.where((s) => s.isCompleted).length;

  List<SessionSet> setsFor(int id) =>
      sets.where((s) => s.sessionExerciseId == id).toList()
        ..sort((a, b) => a.position.compareTo(b.position));

  bool get isMastery =>
      attempt != null || isMasterySession(session, exercises);

  String? get trackId {
    if (attempt != null && attempt!.trackId.isNotEmpty) {
      return attempt!.trackId;
    }
    final match = RegExp(r'Track:\s*([a-zA-Z0-9_]+)').firstMatch(session.notes);
    if (match != null) return match.group(1);
    final lowerName = session.name.toLowerCase();
    if (lowerName.contains('push-up mastery')) return TrackIds.homePushups;
    if (lowerName.contains('pull-up mastery')) return TrackIds.homePullups;
    if (lowerName.contains('legs mastery')) return TrackIds.gymLegs;
    if (lowerName.contains('push mastery')) return TrackIds.gymPush;
    if (lowerName.contains('pull mastery')) return TrackIds.gymPull;
    return null;
  }

  String? get trackDisplayName {
    final id = trackId;
    return id != null ? trackDisplayLabel(id) : null;
  }

  int? get levelNumber =>
      attempt?.levelNumber ?? masteryLevelNumberForSession(session);

  /// Clean workout title without redundant `[Track] Lvl X:` prefix when track
  /// and level badges are already displayed.
  String get cleanWorkoutTitle {
    final stripped = session.name
        .replaceFirst(RegExp(r'^\[[^\]]+\]\s*Lvl\s*\d+\s*:\s*'), '')
        .trim();
    return stripped.isEmpty ? session.name : stripped;
  }

  /// Returns `'gym'` or `'home'` for filtering.
  String get environment {
    final id = trackId;
    if (id != null && TrackIds.isValid(id)) {
      return TrackIds.category(id);
    }
    final lowerName = session.name.toLowerCase();
    if (lowerName.contains('home') ||
        lowerName.contains('push-up') ||
        lowerName.contains('pull-up')) {
      return 'home';
    }
    if (lowerName.contains('gym') ||
        exercises.any((e) => usesExternalLoad(e))) {
      return 'gym';
    }
    return 'home';
  }

  int get totalPrescribedSets => sets.length;

  int get successfulSetsCount {
    final exMap = {for (final e in exercises) e.id: e};
    var count = 0;
    for (final s in sets) {
      final ex = exMap[s.sessionExerciseId];
      if (ex != null &&
          evaluateHistoricalSet(ex, s) == SetEvaluationStatus.passed) {
        count++;
      }
    }
    return count;
  }

  int get failedSetsCount {
    final exMap = {for (final e in exercises) e.id: e};
    var count = 0;
    for (final s in sets) {
      final ex = exMap[s.sessionExerciseId];
      if (ex != null &&
          evaluateHistoricalSet(ex, s) == SetEvaluationStatus.failed) {
        count++;
      }
    }
    return count;
  }

  int get pendingSetsCount {
    final exMap = {for (final e in exercises) e.id: e};
    var count = 0;
    for (final s in sets) {
      final ex = exMap[s.sessionExerciseId];
      if (ex == null ||
          evaluateHistoricalSet(ex, s) == SetEvaluationStatus.pending) {
        count++;
      }
    }
    return count;
  }

  List<int> get autoSkippedLevelNumbers {
    final nums = autoSkippedLevels.map((r) => r.levelNumber).toSet().toList()
      ..sort();
    return nums;
  }

  int? get nextUnlockedLevelNumber {
    if (!isMastery || status != WorkoutHistoryStatus.passed) return null;
    final lvl = levelNumber;
    if (lvl == null) return null;
    final skipped = autoSkippedLevelNumbers;
    final highestPassed = skipped.isNotEmpty ? skipped.last : lvl;
    return highestPassed < 80 ? highestPassed + 1 : null;
  }

  WorkoutHistoryStatus get status {
    if (!isFinished || (attempt?.isAbandoned ?? false) || sets.isEmpty) {
      return WorkoutHistoryStatus.incomplete;
    }
    if (isMastery) {
      if (attempt != null) {
        return attempt!.isPassed
            ? WorkoutHistoryStatus.passed
            : WorkoutHistoryStatus.failed;
      }
      if (pendingSetsCount == sets.length) {
        return WorkoutHistoryStatus.incomplete;
      }
      return (failedSetsCount == 0 && pendingSetsCount == 0)
          ? WorkoutHistoryStatus.passed
          : WorkoutHistoryStatus.failed;
    }
    if (completedCount == 0 || pendingSetsCount > 0) {
      return WorkoutHistoryStatus.incomplete;
    }
    return WorkoutHistoryStatus.completed;
  }

  bool matchesFilter(HistoryFilter filter) => switch (filter) {
    HistoryFilter.all => true,
    HistoryFilter.gym => environment == 'gym',
    HistoryFilter.home => environment == 'home',
    HistoryFilter.passed => status == WorkoutHistoryStatus.passed,
    HistoryFilter.failed => status == WorkoutHistoryStatus.failed,
  };
}

class TrainingArchive {
  const TrainingArchive(
    this.workouts, {
    List<CompletedWorkout>? allWorkouts,
  }) : _allWorkouts = allWorkouts;

  /// Finished workouts (`session.completedAt != null`), used by Progress charts
  /// and personal records.
  final List<CompletedWorkout> workouts;
  final List<CompletedWorkout>? _allWorkouts;

  /// All persisted workout sessions (both finished and unfinished/incomplete),
  /// used by the History screen and calendar.
  List<CompletedWorkout> get historyWorkouts => _allWorkouts ?? workouts;

  CompletedWorkout? session(int id) =>
      historyWorkouts.where((w) => w.session.id == id).firstOrNull ??
      workouts.where((w) => w.session.id == id).firstOrNull;

  Map<DateTime, List<CompletedWorkout>> get byDay {
    final groups = <DateTime, List<CompletedWorkout>>{};
    for (final workout in workouts) {
      groups.putIfAbsent(workout.day, () => []).add(workout);
    }
    return groups;
  }

  Map<DateTime, List<CompletedWorkout>> byDayForHistory({
    HistoryFilter filter = HistoryFilter.all,
  }) {
    final groups = <DateTime, List<CompletedWorkout>>{};
    for (final workout in historyWorkouts) {
      if (!workout.matchesFilter(filter)) continue;
      groups.putIfAbsent(workout.day, () => []).add(workout);
    }
    return groups;
  }

  List<CompletedWorkout> filterHistory({
    HistoryFilter filter = HistoryFilter.all,
    DateTime? day,
  }) {
    final targetDay = day == null ? null : trainingDay(day);
    return historyWorkouts
        .where(
          (w) =>
              w.matchesFilter(filter) &&
              (targetDay == null || w.day == targetDay),
        )
        .toList();
  }

  List<CompletedWorkout> filter({
    String? type,
    DateTime? from,
    DateTime? through,
  }) {
    final start = from == null ? null : trainingDay(from);
    final last = through == null ? null : trainingDay(through);
    final end = last == null
        ? null
        : DateTime(last.year, last.month, last.day + 1);
    return workouts
        .where(
          (w) =>
              (type == null || w.session.name == type) &&
              (start == null || !w.day.isBefore(start)) &&
              (end == null || w.day.isBefore(end)),
        )
        .toList();
  }
}
