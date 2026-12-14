import 'dart:math' as math;

import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';
import '../../../core/exercises/performance_validity.dart';
import '../../history/data/training_archive.dart';
import '../../workout/data/workout_exercise_rules.dart';

enum ProgressRange {
  days30('30 days'),
  days90('90 days'),
  sixMonths('6 months'),
  allTime('All time');

  const ProgressRange(this.label);
  final String label;
  DateTime? start(DateTime now) {
    final day = trainingDay(now);
    return switch (this) {
      days30 => DateTime(day.year, day.month, day.day - 29),
      days90 => DateTime(day.year, day.month, day.day - 89),
      sixMonths => _monthsEarlier(day, 6),
      allTime => null,
    };
  }
}

DateTime _monthsEarlier(DateTime day, int count) {
  final month = DateTime(day.year, day.month - count);
  return DateTime(
    month.year,
    month.month,
    math.min(day.day, DateTime(month.year, month.month + 1, 0).day),
  );
}

enum ProgressMetric {
  weight('Weight', 'kg'),
  reps('Reps', 'reps'),
  volume('Volume', 'kg x reps'),
  hold('Hold', 'seconds'),
  assistance('Assistance', 'kg assistance'),
  oneRm('Est. 1RM', 'kg');

  const ProgressMetric(this.label, this.unit);
  final String label, unit;
}

class AnalyticsExercise {
  const AnalyticsExercise({
    required this.key,
    required this.name,
    required this.equipment,
    required this.category,
    required this.names,
    this.loadConvention,
  });
  final String key, name, equipment, category;
  final Set<String> names;
  final String? loadConvention;
  bool get perDumbbell => loadConvention == null
      ? equipment.toLowerCase().contains('dumbbell')
      : loadConvention == 'per_hand_kg';
  bool matches(String query) => '${names.join(' ')} $equipment $category'
      .toLowerCase()
      .contains(query.toLowerCase().trim());
}

List<AnalyticsExercise> analyticsExercises(TrainingArchive archive) {
  final entries = <String, SessionExercise>{};
  final names = <String, Set<String>>{};
  // Archive order is newest first; display the most recent historical name.
  for (final workout in archive.workouts) {
    for (final exercise in workout.exercises) {
      final key = exerciseHistoryKey(exercise);
      entries.putIfAbsent(key, () => exercise);
      names.putIfAbsent(key, () => {}).add(exercise.name);
    }
  }
  return [
    for (final entry in entries.entries)
      AnalyticsExercise(
        key: entry.key,
        name: entry.value.name,
        equipment: entry.value.equipment,
        category: entry.value.category,
        names: names[entry.key]!,
        loadConvention: ExerciseIdentity.convention(entry.value),
      ),
  ]..sort((a, b) => a.name.compareTo(b.name));
}

bool isWeightedResult(SessionExercise exercise, SessionSet set) =>
    isValidRecordedSet(exercise, set) &&
    exercise.category.toLowerCase() != 'cardio' &&
    !usesHold(exercise, set) &&
    !usesAssistance(exercise, set) &&
    set.assistanceKg == null &&
    set.weightKg != null &&
    set.weightKg!.isFinite &&
    set.weightKg! >= 0 &&
    (set.reps ?? 0) > 0;

double? estimatedOneRm(SessionExercise exercise, SessionSet set) {
  if (!isWeightedResult(exercise, set) ||
      exercise.category.toLowerCase() != 'strength' ||
      !RegExp(
        r'barbell|dumbbell|kettlebell|smith',
        caseSensitive: false,
      ).hasMatch(exercise.equipment) ||
      !RegExp(
        r'press|squat|deadlift|row',
        caseSensitive: false,
      ).hasMatch(exercise.name) ||
      (set.reps ?? 0) > 10) {
    return null;
  }
  final result = set.reps == 1
      ? set.weightKg!
      : set.weightKg! * (1 + set.reps! / 30);
  return result.isFinite ? result : null;
}

double? _maximum(Iterable<num?> values) {
  final valid = values
      .whereType<num>()
      .where((v) => v.isFinite)
      .map((v) => v.toDouble());
  return valid.isEmpty ? null : valid.reduce(math.max);
}

double? _minimum(Iterable<num?> values) {
  final valid = values
      .whereType<num>()
      .where((v) => v.isFinite)
      .map((v) => v.toDouble());
  return valid.isEmpty ? null : valid.reduce(math.min);
}

double? _sum(Iterable<double?> values) {
  final valid = values.whereType<double>().toList();
  if (valid.isEmpty) return null;
  final sum = valid.fold(0.0, (a, b) => a + b);
  return sum.isFinite ? sum : null;
}

class ExercisePerformance {
  const ExercisePerformance({
    required this.workout,
    required this.values,
    required this.completedSets,
  });
  final CompletedWorkout workout;
  final Map<ProgressMetric, double?> values;
  final int completedSets;
  double? value(ProgressMetric metric) => values[metric];
}

class ProgressPoint {
  const ProgressPoint({
    required this.day,
    required this.values,
    required this.sessions,
  });
  final DateTime day;
  final Map<ProgressMetric, double?> values;
  final List<CompletedWorkout> sessions;
  double? value(ProgressMetric metric) => values[metric];
  double get x =>
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch /
      Duration.millisecondsPerDay;
}

class ExerciseAnalytics {
  const ExerciseAnalytics({
    required this.performances,
    required this.points,
    required this.records,
    required this.totalVolume,
  });
  final List<ExercisePerformance> performances;
  final List<ProgressPoint> points;
  // Volume PR is the highest volume in a single session, not a calendar-day sum.
  final Map<ProgressMetric, double?> records;
  final double? totalVolume;
  List<ProgressMetric> get metrics => ProgressMetric.values
      .where((m) => points.any((p) => p.value(m) != null))
      .toList();
}

ExerciseAnalytics calculateAnalytics(
  TrainingArchive archive,
  String key,
  ProgressRange range,
  DateTime now,
) {
  final performances = <ExercisePerformance>[];
  for (final workout in archive.filter(
    from: range.start(now),
    through: trainingDay(now),
  )) {
    final pairs = <({SessionExercise exercise, SessionSet set})>[];
    final seenSets = <int>{};
    for (final exercise in workout.exercises.where(
      (e) => exerciseHistoryKey(e) == key,
    )) {
      for (final set
          in workout
              .setsFor(exercise.id)
              .where(
                (s) =>
                    isValidRecordedSet(exercise, s) &&
                    seenSets.add(s.id) &&
                    ((s.reps ?? 0) > 0 ||
                        (s.holdSeconds ?? 0) > 0 ||
                        exercise.category.toLowerCase() == 'cardio'),
              )) {
        pairs.add((exercise: exercise, set: set));
      }
    }
    if (pairs.isEmpty) continue;
    final weighted = pairs
        .where((p) => isWeightedResult(p.exercise, p.set))
        .toList();
    final values = <ProgressMetric, double?>{
      ProgressMetric.weight: _maximum(weighted.map((p) => p.set.weightKg)),
      ProgressMetric.reps: _maximum(pairs.map((p) => p.set.reps)),
      ProgressMetric.hold: _maximum(pairs.map((p) => p.set.holdSeconds)),
      ProgressMetric.volume: _sum(
        weighted.map((p) => p.set.weightKg! * p.set.reps!),
      ),
      ProgressMetric.assistance: _minimum(
        pairs
            .where(
              (p) =>
                  usesAssistance(p.exercise, p.set) ||
                  p.set.assistanceKg != null,
            )
            .map((p) => p.set.assistanceKg),
      ),
      ProgressMetric.oneRm: _maximum(
        weighted.map((p) => estimatedOneRm(p.exercise, p.set)),
      ),
    };
    performances.add(
      ExercisePerformance(
        workout: workout,
        values: values,
        completedSets: pairs.length,
      ),
    );
  }
  performances.sort((a, b) {
    final date = b.workout.session.completedAt!.compareTo(
      a.workout.session.completedAt!,
    );
    return date != 0
        ? date
        : b.workout.session.id.compareTo(a.workout.session.id);
  });
  final groups = <DateTime, List<ExercisePerformance>>{};
  for (final performance in performances) {
    groups.putIfAbsent(performance.workout.day, () => []).add(performance);
  }
  final points = [
    for (final group in groups.entries)
      ProgressPoint(
        day: group.key,
        values: {
          for (final metric in ProgressMetric.values)
            metric: switch (metric) {
              ProgressMetric.volume => _sum(
                group.value.map((p) => p.value(metric)),
              ),
              ProgressMetric.assistance => _minimum(
                group.value.map((p) => p.value(metric)),
              ),
              _ => _maximum(group.value.map((p) => p.value(metric))),
            },
        },
        sessions: group.value.map((p) => p.workout).toList(),
      ),
  ]..sort((a, b) => a.day.compareTo(b.day));
  return ExerciseAnalytics(
    performances: performances,
    points: points,
    records: {
      for (final metric in ProgressMetric.values)
        metric: metric == ProgressMetric.assistance
            ? null
            : _maximum(performances.map((p) => p.value(metric))),
    },
    totalVolume: _sum(performances.map((p) => p.value(ProgressMetric.volume))),
  );
}

String metricNumber(num? value) {
  if (value == null || !value.isFinite) return '--';
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

double? totalTrainingVolume(
  TrainingArchive archive,
  ProgressRange range,
  DateTime now,
) {
  final volumes = <double>[];
  for (final workout in archive.filter(
    from: range.start(now),
    through: trainingDay(now),
  )) {
    for (final exercise in workout.exercises) {
      for (final set in workout.setsFor(exercise.id)) {
        if (isWeightedResult(exercise, set)) {
          volumes.add(set.weightKg! * set.reps!);
        }
      }
    }
  }
  return _sum(volumes);
}
