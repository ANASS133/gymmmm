import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/features/workout/presentation/workout_save_queue.dart';

void main() {
  test('Autosave preserves keystroke order across failure and retry', () async {
    final queue = WorkoutSaveQueue();
    addTearDown(queue.dispose);
    var offline = true;
    final saved = <int>[];
    Future<void> write(int value) async {
      if (offline) throw StateError('disk failure');
      saved.add(value);
    }

    queue.run(() => write(1));
    queue.run(() => write(12));
    queue.run(() => write(125));
    await queue.settled;
    expect(saved, isEmpty);
    expect(queue.hasFailed, isTrue);
    expect(queue.isClean, isFalse);
    offline = false;
    await queue.retry();
    expect(saved, [1, 12, 125]);
    expect(queue.isClean, isTrue);
  });

  test(
    'Invalid raw values block leaving until corrected or their set is removed',
    () {
      final queue = WorkoutSaveQueue();
      addTearDown(queue.dispose);
      queue.validate('1/reps', 'Invalid');
      queue.validate('2/weightKg', 'Invalid');
      queue.forgetSets([1]);
      expect(queue.isClean, isFalse);
      queue.validate('2/weightKg', null);
      expect(queue.isClean, isTrue);
    },
  );
}
