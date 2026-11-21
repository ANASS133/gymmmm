import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/features/history/data/training_archive.dart';
import 'package:forge_fitness/features/progress/data/exercise_analytics.dart';

import 'analytics_fixtures.dart';

void main() {
  final now = DateTime(2026, 1, 31);

  test('Empty data has no PRs, points, volume or invented zeros', () {
    final result = calculateAnalytics(
      const TrainingArchive([]),
      'missing',
      ProgressRange.allTime,
      now,
    );
    expect(result.performances, isEmpty);
    expect(result.points, isEmpty);
    expect(result.metrics, isEmpty);
    expect(result.records.values.every((v) => v == null), isTrue);
    expect(result.totalVolume, isNull);
    expect(
      totalTrainingVolume(
        const TrainingArchive([]),
        ProgressRange.allTime,
        now,
      ),
      isNull,
    );
  });

  test('PRs use completed actual sets; daily volume sums sessions and session-volume PR stays distinct', () {
    final first = recordedWorkout(
      id: 1,
      date: DateTime(2026, 1, 1, 9),
      sets: [
        loggedSet(reps: 10, kg: 10),
        loggedSet(reps: 8, kg: 12),
        loggedSet(reps: 99, kg: 999, completed: false),
      ],
    );
    final second = recordedWorkout(
      id: 2,
      date: DateTime(2026, 1, 1, 20),
      sets: [loggedSet(reps: 5, kg: 20)],
    );
    final third = recordedWorkout(
      id: 3,
      date: DateTime(2026, 1, 3),
      sets: [loggedSet(reps: 12, kg: 15)],
    );
    final archive = archiveOf([first, second, third]);
    final result = calculateAnalytics(
      archive,
      exerciseHistoryKey(first.exercises.single),
      ProgressRange.allTime,
      now,
    );
    expect(result.records[ProgressMetric.weight], 20);
    expect(result.records[ProgressMetric.reps], 12);
    expect(result.records[ProgressMetric.volume], 196);
    expect(result.records[ProgressMetric.hold], isNull);
    expect(
      result.records[ProgressMetric.oneRm],
      closeTo(20 * (1 + 5 / 30), .00001),
    );
    expect(result.totalVolume, 476);
    expect(result.points, hasLength(2));
    expect(result.points.first.value(ProgressMetric.volume), 296);
    expect(result.points.first.value(ProgressMetric.weight), 20);
    expect(result.points.first.value(ProgressMetric.reps), 10);
    expect(result.points.first.sessions, hasLength(2));
    expect(result.points.last.x - result.points.first.x, 2);
    expect(result.performances.map((p) => p.workout.session.id), [3, 2, 1]);
    expect(totalTrainingVolume(archive, ProgressRange.allTime, now), 476);
  });

  test('Dumbbells keep per-dumbbell load and volume, without doubling', () {
    final workout = recordedWorkout(
      id: 1,
      date: now,
      equipment: 'Dumbbells',
      exerciseName: 'Dumbbell Press',
      sets: [loggedSet(kg: 20, reps: 10)],
    );
    final archive = archiveOf([workout]);
    final result = calculateAnalytics(
      archive,
      exerciseHistoryKey(workout.exercises.single),
      ProgressRange.allTime,
      now,
    );
    expect(analyticsExercises(archive).single.perDumbbell, isTrue);
    expect(result.records[ProgressMetric.weight], 20);
    expect(result.totalVolume, 200);
    expect(result.records[ProgressMetric.oneRm], closeTo(26.666666, .0001));
  });

  test('Assistance is a separate lower-is-better series, never weight, volume or 1RM', () {
    final workout = recordedWorkout(
      id: 1,
      date: now,
      equipment: 'Assisted machine',
      exerciseName: 'Assisted Pull-up',
      category: 'Calisthenics',
      sets: [
        loggedSet(kg: 100, assistance: 25, reps: 8),
        loggedSet(kg: 150, assistance: 20, reps: 6),
      ],
    );
    final result = calculateAnalytics(
      archiveOf([workout]),
      exerciseHistoryKey(workout.exercises.single),
      ProgressRange.allTime,
      now,
    );
    expect(result.records[ProgressMetric.weight], isNull);
    expect(result.records[ProgressMetric.volume], isNull);
    expect(result.records[ProgressMetric.oneRm], isNull);
    expect(result.totalVolume, isNull);
    expect(result.points.single.value(ProgressMetric.assistance), 20);
    expect(result.records[ProgressMetric.reps], 8);
    final explicitZero = recordedWorkout(
      id: 2,
      date: now,
      sets: [loggedSet(kg: 20, assistance: 0, reps: 8)],
    );
    expect(
      calculateAnalytics(
        archiveOf([explicitZero]),
        exerciseHistoryKey(explicitZero.exercises.single),
        ProgressRange.allTime,
        now,
      ).totalVolume,
      isNull,
    );
  });

  test('Bodyweight reps and manual holds have no invented weighted load', () {
    final body = recordedWorkout(
      id: 1,
      date: now,
      equipment: 'Bodyweight',
      exerciseName: 'Push-up',
      category: 'Calisthenics',
      sets: [loggedSet(reps: 25)],
    );
    final hold = recordedWorkout(
      id: 2,
      date: now,
      equipment: 'Parallettes',
      exerciseName: 'L-sit',
      category: 'Skill',
      identity: 2,
      sets: [
        loggedSet(hold: 15),
        loggedSet(hold: 30),
        loggedSet(hold: 90, completed: false),
      ],
    );
    final archive = archiveOf([body, hold]);
    final bodyStats = calculateAnalytics(
      archive,
      exerciseHistoryKey(body.exercises.single),
      ProgressRange.allTime,
      now,
    );
    final holds = calculateAnalytics(
      archive,
      exerciseHistoryKey(hold.exercises.single),
      ProgressRange.allTime,
      now,
    );
    expect(bodyStats.records[ProgressMetric.reps], 25);
    expect(bodyStats.totalVolume, isNull);
    expect(holds.records[ProgressMetric.hold], 30);
    expect(holds.metrics, [ProgressMetric.hold]);
    expect(holds.totalVolume, isNull);
    expect(totalTrainingVolume(archive, ProgressRange.allTime, now), isNull);
  });

  test('1RM excludes isolation, machines, high reps and assistance; singles use actual load', () {
    final single = recordedWorkout(
      id: 1,
      date: now,
      sets: [loggedSet(kg: 80, reps: 1)],
    );
    expect(estimatedOneRm(single.exercises.single, single.sets.single), 80);
    for (final workout in [
      recordedWorkout(id: 2, date: now, sets: [loggedSet(kg: 20, reps: 11)]),
      recordedWorkout(
        id: 3,
        date: now,
        exerciseName: 'Lateral Raise',
        equipment: 'Dumbbells',
        sets: [loggedSet(kg: 10, reps: 8)],
      ),
      recordedWorkout(
        id: 4,
        date: now,
        exerciseName: 'Seated Row',
        equipment: 'Cable',
        sets: [loggedSet(kg: 60, reps: 8)],
      ),
      recordedWorkout(
        id: 5,
        date: now,
        sets: [loggedSet(kg: 60, reps: 8, assistance: 10)],
      ),
    ]) {
      expect(
        estimatedOneRm(workout.exercises.single, workout.sets.single),
        isNull,
      );
    }
  });

  test('Date windows are calendar-based, inclusive, and six months clamp month ends', () {
    expect(ProgressRange.days30.start(now), DateTime(2026, 1, 2));
    expect(
      ProgressRange.sixMonths.start(DateTime(2026, 8, 31)),
      DateTime(2026, 2, 28),
    );
    expect(
      ProgressRange.sixMonths.start(DateTime(2024, 8, 31)),
      DateTime(2024, 2, 29),
    );
    final archive = archiveOf([
      for (var day = 1; day <= 3; day++)
        recordedWorkout(
          id: day,
          date: DateTime(2026, 1, day, 23, 59),
          sets: [loggedSet(reps: day, kg: 10)],
        ),
    ]);
    final key = exerciseHistoryKey(archive.workouts.first.exercises.single);
    final result = calculateAnalytics(archive, key, ProgressRange.days30, now);
    expect(result.performances, hasLength(2));
    expect(
      archive.filter(from: DateTime(2026, 1, 2), through: DateTime(2026, 1, 2)),
      hasLength(1),
    );
    expect(archive.byDay.keys, contains(DateTime(2026, 1, 2)));
    final utc = DateTime.utc(2026, 2, 1);
    final local = utc.toLocal();
    expect(trainingDay(utc), DateTime(local.year, local.month, local.day));
  });

  test('Stable identities retain name aliases but never mix equipment conventions or new IDs', () {
    final old = recordedWorkout(
      id: 1,
      date: DateTime(2026, 1, 1),
      sets: [loggedSet(kg: 10, reps: 10)],
    );
    final renamed = recordedWorkout(
      id: 2,
      date: DateTime(2026, 1, 2),
      exerciseName: 'New name',
      sets: [loggedSet(kg: 20, reps: 10)],
    );
    final dumbbell = recordedWorkout(
      id: 3,
      date: DateTime(2026, 1, 3),
      equipment: 'Dumbbells',
      sets: [loggedSet(kg: 15, reps: 10)],
    );
    final recreated = recordedWorkout(
      id: 4,
      date: DateTime(2026, 1, 4),
      identity: 99,
      sets: [loggedSet(kg: 25, reps: 10)],
    );
    final choices = analyticsExercises(
      archiveOf([old, renamed, dumbbell, recreated]),
    );
    expect(choices, hasLength(3));
    final matching = choices.singleWhere(
      (e) => e.key == exerciseHistoryKey(old.exercises.single),
    );
    expect(matching.name, 'New name');
    expect(matching.matches('Bench Press'), isTrue);
    expect(matching.matches('barbell'), isTrue);
    expect(
      exerciseHistoryKey(old.exercises.single),
      exerciseHistoryKey(renamed.exercises.single),
    );
    expect(
      exerciseHistoryKey(old.exercises.single),
      isNot(exerciseHistoryKey(dumbbell.exercises.single)),
    );
  });
}
