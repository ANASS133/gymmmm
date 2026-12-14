import '../database/app_database.dart';
import '../../features/workout/data/exercise_swap_catalog.dart';
import 'exercise_identity_catalog.dart';

/// Read-time compatibility layer. Never rewrites historic IDs or guesses an
/// exercise from a substring. The actual swap identity always wins.
abstract final class ExerciseIdentity {
  static final _ids = Expando<String>();
  static final _conventions = Expando<String>();
  static String normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static final Map<String, Set<String>> _aliases = () {
    final result = <String, Set<String>>{};
    for (final entry in canonicalExerciseNames.entries) {
      for (final name in entry.value) {
        result.putIfAbsent(normalize(name), () => {}).add(entry.key);
      }
    }
    return result;
  }();

  static String? forName(String name) {
    final ids = _aliases[normalize(name)];
    return ids?.length == 1 ? ids!.single : null;
  }

  static final Map<String, Set<String>> _legacyStringIds = () {
    final result = <String, Set<String>>{};
    for (final entry in canonicalExerciseNames.entries) {
      for (final name in entry.value) {
        if (forName(name) != entry.key) continue;
        final id = name
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
            .replaceAll(RegExp(r'^_+|_+$'), '');
        result.putIfAbsent(id, () => {}).add(entry.key);
      }
    }
    return result;
  }();

  static String canonicalizeId(String raw) {
    final id = raw.trim();
    if (canonicalExerciseNames.containsKey(id)) return id;
    final aliases = _legacyStringIds[id];
    return aliases?.length == 1 ? aliases!.single : id;
  }

  static String libraryId(Exercise exercise) =>
      forName(exercise.name) ??
      'library:${exercise.id}:${normalize(exercise.name)}';

  static String definitionId(String raw, String name) {
    final id = canonicalizeId(raw);
    // An overloaded legacy ID needs its snapshotted variation, not a guess.
    if (id == 'calf_raise') return forName(name) ?? '$id:${normalize(name)}';
    return id;
  }

  static String canonicalId(SessionExercise exercise) =>
      _ids[exercise] ??= _resolveId(exercise);

  static String _resolveId(SessionExercise exercise) {
    final swap = ExerciseSwapInfo.tryParse(exercise.notes);
    final actual = swap?.currentAlternativeId ?? exercise.masteryExerciseId;
    if (actual != null && actual.trim().isNotEmpty)
      return definitionId(actual, exercise.name);
    final known = forName(exercise.name);
    if (known != null) return known;
    final numeric = exercise.historyKey ?? exercise.exerciseId;
    // Renamed unknown variations must not share results just because a mutable
    // numeric library entry was reused. Missing IDs stay isolated per snapshot.
    return numeric == null
        ? 'snapshot:${exercise.id}'
        : 'library:$numeric:${normalize(exercise.name)}';
  }

  static String convention(SessionExercise exercise) =>
      _conventions[exercise] ??= _resolveConvention(exercise);

  static String _resolveConvention(SessionExercise exercise) {
    final id = canonicalId(exercise);
    final equipment = normalize(exercise.equipment);
    if ({'weighted_dip', 'weighted_pullup', 'weighted_pushup'}.contains(id)) {
      return 'added_kg';
    }
    if (exercise.notes.contains('[LOAD_TOTAL]') ||
        equipment.contains('total')) {
      return 'total_kg';
    }
    if (equipment.contains('dumbbell')) {
      return {'goblet_squat', 'one_arm_dumbbell_row'}.contains(id)
          ? 'single_dumbbell_kg'
          : 'per_hand_kg';
    }
    if (equipment.contains('barbell') ||
        (exercise.masteryExerciseId != null &&
            equipment == 'machine' &&
            (id.startsWith('barbell_') ||
                {'overhead_press', 'hip_thrust'}.contains(id)))) {
      return 'total_kg';
    }
    if (equipment.contains('cable')) return 'cable_kg';
    if (equipment.contains('assisted')) return 'assistance_kg';
    if (equipment.contains('machine')) return 'machine_kg';
    if (equipment.contains('smith') || equipment.contains('kettlebell'))
      return equipment;
    const bodyweightEquipment = {
      'bodyweight',
      'pull-up bar',
      'parallel bars',
      'dip station',
      'straight bar',
      'neutral-grip bar',
      'parallettes',
      'bench',
      'wall',
      'low bar',
    };
    return bodyweightEquipment.contains(equipment)
        ? 'bodyweight'
        : 'equipment:$equipment';
  }

  static String historyKey(SessionExercise exercise) =>
      '${canonicalId(exercise)}/${convention(exercise)}';

  static bool perHand(SessionExercise exercise) =>
      convention(exercise) == 'per_hand_kg';

  static List<String> namesFor(String canonicalId) =>
      (canonicalExerciseNames[canonicalId] ?? const [])
          .where((name) => forName(name) == canonicalId)
          .toList();
}
