import 'dart:math' as math;

import '../../../core/database/app_database.dart';
import 'level_models.dart';

class ExerciseLoadType {
  static const barbell = 'barbell';
  static const dumbbellPerHand = 'dumbbell_per_hand';
  static const dumbbellSingle = 'dumbbell_single';
  static const machine = 'machine';
  static const weightedBodyweight = 'weighted_bodyweight';
  static const assistedMachine = 'assisted_machine';
  static const bodyweight = 'bodyweight';

  static const allConfigurable = [
    barbell,
    dumbbellPerHand,
    dumbbellSingle,
    machine,
    assistedMachine,
    weightedBodyweight,
  ];

  static String label(String loadType) => switch (loadType) {
    barbell => 'Barbell (total weight)',
    dumbbellPerHand => 'Dumbbells (per hand)',
    dumbbellSingle => 'Single Dumbbell',
    machine => 'Machine / Cable',
    assistedMachine => 'Assisted Machine',
    weightedBodyweight => 'Weighted Bodyweight (+kg)',
    _ => 'Bodyweight',
  };
}

class MissingBaselineException implements Exception {
  const MissingBaselineException(this.missingExercises);

  final List<ExerciseTargetDefinition> missingExercises;

  @override
  String toString() {
    final names = missingExercises.map((e) => e.name).join(', ');
    return 'Configure starting baselines before starting: $names';
  }
}

class ResolvedExerciseTarget {
  const ResolvedExerciseTarget({
    required this.exercise,
    required this.loadType,
    required this.needsBaseline,
    required this.hasBaseline,
    this.baseline,
    this.rawTargetWeightKg,
    this.resolvedTargetWeightKg,
    this.rawTargetAssistanceKg,
    this.resolvedTargetAssistanceKg,
    this.exceedsAvailableEquipment = false,
    this.equipmentWarning,
  });

  final ExerciseTargetDefinition exercise;
  final String loadType;
  final bool needsBaseline;
  final bool hasBaseline;
  final ExerciseBaseline? baseline;
  final double? rawTargetWeightKg;
  final double? resolvedTargetWeightKg;
  final double? rawTargetAssistanceKg;
  final double? resolvedTargetAssistanceKg;
  final bool exceedsAvailableEquipment;
  final String? equipmentWarning;

  bool get isPerHand => loadType == ExerciseLoadType.dumbbellPerHand;
  bool get isWeightedBodyweight =>
      loadType == ExerciseLoadType.weightedBodyweight;
  bool get isMissingBaseline => needsBaseline && !hasBaseline;

  /// Returns an [ExerciseTargetDefinition] with concrete kg targets populated
  /// so the progression validator can compare actual sets directly against kg.
  ExerciseTargetDefinition toConcreteDefinition() {
    return ExerciseTargetDefinition(
      id: exercise.id,
      name: exercise.name,
      sets: exercise.sets,
      targetReps: exercise.targetReps,
      targetHoldSeconds: exercise.targetHoldSeconds,
      targetWeightKg: resolvedTargetWeightKg ?? exercise.targetWeightKg,
      targetAssistanceKg:
          resolvedTargetAssistanceKg ?? exercise.targetAssistanceKg,
      perSide: exercise.perSide,
      category: exercise.category,
      equipment: exercise.equipment,
      notes: exercise.notes,
      loadDescription: exercise.loadDescription,
      assistanceDescription: exercise.assistanceDescription,
      baselineLoadPercent: exercise.baselineLoadPercent,
      loadPerHand: exercise.loadPerHand,
      assistanceReductionKg: exercise.assistanceReductionKg,
      assistanceVariation: exercise.assistanceVariation,
      setTargets: exercise.setTargets,
    );
  }

  /// Human-readable kg display string (never invents a weight if baseline is missing).
  String get formattedLoadLabel {
    if (isMissingBaseline) {
      return 'Set baseline';
    }
    if (exercise.isUnconfigured) {
      return 'Calibrate on equipment';
    }
    if (resolvedTargetWeightKg != null && resolvedTargetWeightKg! > 0) {
      final kg = GymWeightProgression.formatKg(resolvedTargetWeightKg!);
      if (isWeightedBodyweight) return '+$kg kg added';
      if (isPerHand) return '$kg kg per hand';
      return '$kg kg';
    }
    if (resolvedTargetAssistanceKg != null) {
      final kg = GymWeightProgression.formatKg(resolvedTargetAssistanceKg!);
      return 'max $kg kg assist';
    }
    if (exercise.assistanceDescription != null &&
        exercise.assistanceDescription!.isNotEmpty) {
      return exercise.assistanceDescription!;
    }
    if (exercise.loadDescription != null &&
        exercise.loadDescription!.isNotEmpty) {
      return exercise.loadDescription!;
    }
    return '';
  }

  /// Concise summary like: "3 × 10 — 30 kg" or "3 × 8 — 10 kg per hand".
  String get targetSummary {
    final repOrHold = exercise.targetReps != null
        ? '${exercise.sets} × ${exercise.targetReps}'
        : exercise.targetHoldSeconds != null
        ? '${exercise.sets} × ${exercise.targetHoldSeconds}s hold'
        : '${exercise.sets} sets';
    final parts = <String>[
      repOrHold,
      if (exercise.perSide) 'each side',
      if (formattedLoadLabel.isNotEmpty) formattedLoadLabel,
    ];
    return parts.join(' — ');
  }
}

class ResolvedLevelTargets {
  const ResolvedLevelTargets({
    required this.level,
    required this.exercises,
  });

  final LevelDefinition level;
  final List<ResolvedExerciseTarget> exercises;

  List<ExerciseTargetDefinition> get missingBaselineExercises => [
    for (final ex in exercises)
      if (ex.isMissingBaseline) ex.exercise,
  ];

  List<ResolvedExerciseTarget> get equipmentWarningExercises => [
    for (final ex in exercises)
      if (ex.equipmentWarning != null) ex,
  ];

  bool get hasAllRequiredBaselines => missingBaselineExercises.isEmpty;

  /// Returns a [LevelDefinition] with concrete kg targets populated for every
  /// exercise that has a configured baseline (or explicit absolute kg).
  LevelDefinition toConcreteLevel() {
    return LevelDefinition(
      id: level.id,
      number: level.number,
      sectionId: level.sectionId,
      title: level.title,
      description: level.description,
      exercises: exercises.map((e) => e.toConcreteDefinition()).toList(),
    );
  }
}

class GymWeightProgression {
  static const double defaultBarWeightKg = 20.0;
  static const double defaultMachineIncrementKg = 2.5;
  static const List<double> defaultBarbellPlatesKg = [
    25.0,
    20.0,
    15.0,
    10.0,
    5.0,
    2.5,
    1.25,
  ];

  /// Standard 2.5 kg gym dumbbell rack (2.5 kg to 50 kg in 2.5 kg increments).
  /// Avoids unrealistic 14 kg / 16 kg / 18 kg targets unless the user explicitly
  /// configures a 2 kg-step rack for their gym.
  static const List<double> defaultDumbbellWeightsKg = [
    2.5,
    5.0,
    7.5,
    10.0,
    12.5,
    15.0,
    17.5,
    20.0,
    22.5,
    25.0,
    27.5,
    30.0,
    32.5,
    35.0,
    37.5,
    40.0,
    42.5,
    45.0,
    47.5,
    50.0,
  ];

  static const List<double> compactGymDumbbellPresetKg = [
    5.0,
    7.5,
    10.0,
    12.5,
    15.0,
    17.5,
    20.0,
    22.5,
    25.0,
  ];

  static const List<double> lightPlusStandardDumbbellPresetKg = [
    1.0,
    2.0,
    3.0,
    4.0,
    5.0,
    7.5,
    10.0,
    12.5,
    15.0,
    17.5,
    20.0,
    22.5,
    25.0,
    27.5,
    30.0,
  ];

  static const _legacyAutoFilledDumbbellCsv =
      '2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22.5, 25, 27.5, 30, 32.5, 35, 37.5, 40, 42.5, 45, 47.5, 50';

  static const _epsilon = 1e-9;

  /// Normalizes a saved dumbbell CSV so baselines saved with the old 2 kg
  /// auto-filled default seamlessly use [defaultDumbbellWeightsKg], while
  /// preserving any user-customized dumbbell list.
  static List<double>? effectiveDumbbellsForBaseline(String? csv) {
    if (csv == null || csv.trim().isEmpty) return null;
    if (csv.trim() == _legacyAutoFilledDumbbellCsv) return null;
    return parseWeightListCsv(csv);
  }

  /// Infers the equipment/load type for an exercise definition.
  static String inferLoadType(ExerciseTargetDefinition ex) {
    if (ex.assistanceReductionKg != null ||
        (ex.requiresAssistance && ex.assistanceVariation == null)) {
      return ExerciseLoadType.assistedMachine;
    }
    if (ex.loadPerHand) {
      return ExerciseLoadType.dumbbellPerHand;
    }
    final text = '${ex.id} ${ex.name} ${ex.equipment}'.toLowerCase();
    if (text.contains('goblet') || (text.contains('dumbbell') && !ex.loadPerHand)) {
      return ExerciseLoadType.dumbbellSingle;
    }
    if (text.contains('barbell') ||
        text.contains('deadlift') ||
        text.contains('hip_thrust') ||
        text.contains('hip thrust') ||
        text.contains('overhead_press') ||
        text.contains('overhead press') ||
        text.contains('back squat') ||
        (text.contains('squat') && !text.contains('goblet') && !text.contains('hack'))) {
      return ExerciseLoadType.barbell;
    }
    if (text.contains('cable') ||
        text.contains('pulldown') ||
        text.contains('pushdown') ||
        text.contains('face pull') ||
        text.contains('leg press') ||
        text.contains('leg curl') ||
        text.contains('hack squat') ||
        text.contains('seated cable')) {
      return ExerciseLoadType.machine;
    }
    if (ex.targetWeightKg != null && ex.baselineLoadPercent == null) {
      return ExerciseLoadType.weightedBodyweight;
    }
    if (ex.baselineLoadPercent == null && !ex.requiresWeight) {
      return ExerciseLoadType.bodyweight;
    }
    return ExerciseLoadType.machine;
  }

  /// Whether an exercise requires a user-configured baseline to compute kg.
  static bool needsBaseline(ExerciseTargetDefinition ex) =>
      ex.baselineLoadPercent != null || ex.assistanceReductionKg != null;

  /// Collects all distinct baseline-requiring exercises across a track.
  static List<ExerciseTargetDefinition> baselineExercisesForTrack(
    TrackDefinition track,
  ) {
    final seen = <String, ExerciseTargetDefinition>{};
    for (final level in track.levels) {
      for (final ex in level.exercises) {
        if (needsBaseline(ex) && !seen.containsKey(ex.id)) {
          seen[ex.id] = ex;
        }
      }
    }
    return seen.values.toList();
  }

  /// Resolves concrete kg target for a single exercise using its baseline.
  static ResolvedExerciseTarget resolveExercise(
    ExerciseTargetDefinition exercise, {
    ExerciseBaseline? baseline,
  }) {
    final loadType = baseline?.loadType ?? inferLoadType(exercise);
    final requiresBase = needsBaseline(exercise);

    // 1. Explicit fixed weight (e.g. fixed kg in Gym, or absolute added load in calisthenics)
    if (exercise.targetWeightKg != null && exercise.baselineLoadPercent == null) {
      return ResolvedExerciseTarget(
        exercise: exercise,
        loadType: loadType,
        needsBaseline: false,
        hasBaseline: true,
        baseline: baseline,
        rawTargetWeightKg: exercise.targetWeightKg,
        resolvedTargetWeightKg: exercise.targetWeightKg,
      );
    }

    // 1b. Genuinely unconfigured exercise (e.g. Hack Squat without verified machine resistance)
    if (exercise.isUnconfigured) {
      return ResolvedExerciseTarget(
        exercise: exercise,
        loadType: loadType,
        needsBaseline: false,
        hasBaseline: false,
        equipmentWarning:
            'Unverified machine resistance — calibrate weight on equipment',
      );
    }

    // 2. Baseline percentage load (barbell, dumbbell, machine)
    if (exercise.baselineLoadPercent != null) {
      if (baseline == null || baseline.workingWeightKg <= 0) {
        return ResolvedExerciseTarget(
          exercise: exercise,
          loadType: loadType,
          needsBaseline: true,
          hasBaseline: false,
        );
      }
      final multiplier = exercise.baselineLoadPercent! / 100.0;
      final rawKg = baseline.workingWeightKg * multiplier;
      final customPlates = parseWeightListCsv(baseline.availablePlatesCsv);
      final customDumbbells = effectiveDumbbellsForBaseline(
        baseline.availableDumbbellsCsv,
      );
      final resolvedKg = roundTargetLoadKg(
        rawKg: rawKg,
        loadType: loadType,
        barWeightKg: baseline.barWeightKg,
        availablePlatesKg: customPlates,
        availableDumbbellsKg: customDumbbells,
        machineIncrementKg: baseline.machineIncrementKg,
      );

      final (exceeds, warning) = _checkEquipmentPracticality(
        exerciseName: exercise.name,
        loadType: loadType,
        rawKg: rawKg,
        resolvedKg: resolvedKg,
        barWeightKg: baseline.barWeightKg,
        availablePlatesKg: customPlates,
        availableDumbbellsKg: customDumbbells,
      );

      return ResolvedExerciseTarget(
        exercise: exercise,
        loadType: loadType,
        needsBaseline: true,
        hasBaseline: true,
        baseline: baseline,
        rawTargetWeightKg: rawKg,
        resolvedTargetWeightKg: resolvedKg,
        exceedsAvailableEquipment: exceeds,
        equipmentWarning: warning,
      );
    }

    // 3. Baseline assistance reduction (assisted dips / assisted pull-ups)
    if (exercise.assistanceReductionKg != null) {
      if (baseline == null || baseline.workingWeightKg < 0) {
        return ResolvedExerciseTarget(
          exercise: exercise,
          loadType: ExerciseLoadType.assistedMachine,
          needsBaseline: true,
          hasBaseline: false,
        );
      }
      final rawAssist = math.max(
        0.0,
        baseline.workingWeightKg - exercise.assistanceReductionKg!,
      );
      final resolvedAssist = roundMaxAssistanceKg(
        rawAssistanceKg: rawAssist,
        machineIncrementKg: baseline.machineIncrementKg,
      );
      return ResolvedExerciseTarget(
        exercise: exercise,
        loadType: ExerciseLoadType.assistedMachine,
        needsBaseline: true,
        hasBaseline: true,
        baseline: baseline,
        rawTargetAssistanceKg: rawAssist,
        resolvedTargetAssistanceKg: resolvedAssist,
      );
    }

    // 4. Explicit numeric assistance target
    if (exercise.targetAssistanceKg != null) {
      return ResolvedExerciseTarget(
        exercise: exercise,
        loadType: ExerciseLoadType.assistedMachine,
        needsBaseline: false,
        hasBaseline: baseline != null,
        baseline: baseline,
        rawTargetAssistanceKg: exercise.targetAssistanceKg,
        resolvedTargetAssistanceKg: exercise.targetAssistanceKg,
      );
    }

    // 5. Bodyweight / variation-only exercise
    return ResolvedExerciseTarget(
      exercise: exercise,
      loadType: loadType,
      needsBaseline: requiresBase,
      hasBaseline: baseline != null,
      baseline: baseline,
    );
  }

  static (bool exceeds, String? warning) _checkEquipmentPracticality({
    required String exerciseName,
    required String loadType,
    required double rawKg,
    required double resolvedKg,
    double? barWeightKg,
    List<double>? availablePlatesKg,
    List<double>? availableDumbbellsKg,
  }) {
    if (loadType == ExerciseLoadType.dumbbellPerHand ||
        loadType == ExerciseLoadType.dumbbellSingle) {
      final weights =
          (availableDumbbellsKg ?? defaultDumbbellWeightsKg)
              .where((w) => w.isFinite && w > 0)
              .toSet()
              .toList()
            ..sort();
      if (weights.isNotEmpty) {
        final maxAvailable = weights.last;
        final suffix = loadType == ExerciseLoadType.dumbbellPerHand
            ? ' per hand'
            : '';
        if (rawKg > maxAvailable + _epsilon) {
          return (
            true,
            '$exerciseName requires ${formatKg(rawKg)} kg$suffix, which exceeds your highest configured dumbbell (${formatKg(maxAvailable)} kg). Add heavier available dumbbells or adjust your baseline.',
          );
        }
        final jump = resolvedKg - rawKg;
        if (jump > math.max(5.0, rawKg * 0.35) + _epsilon) {
          return (
            true,
            '$exerciseName raw target (${formatKg(rawKg)} kg$suffix) jumps to ${formatKg(resolvedKg)} kg$suffix with your current dumbbell list. Configure intermediate dumbbells or adjust your baseline.',
          );
        }
      }
    } else if (loadType == ExerciseLoadType.barbell) {
      final jump = resolvedKg - rawKg;
      if (jump > 10.0 + _epsilon) {
        return (
          true,
          '$exerciseName raw target (${formatKg(rawKg)} kg) jumps to ${formatKg(resolvedKg)} kg with your configured bar/plates. Add smaller plates (e.g. 1.25 or 2.5 kg) or adjust your baseline.',
        );
      }
    }
    return (false, null);
  }

  /// Resolves every exercise in a level against the user's configured baselines.
  static ResolvedLevelTargets resolveLevel(
    LevelDefinition level,
    Map<String, ExerciseBaseline> baselines,
  ) {
    return ResolvedLevelTargets(
      level: level,
      exercises: [
        for (final ex in level.exercises)
          resolveExercise(ex, baseline: baselines[ex.id]),
      ],
    );
  }

  /// Deterministic, equipment-aware rounding UP (ceiling) for added resistance.
  /// Rounding up ensures mastery requirements are never silently weakened.
  static double roundTargetLoadKg({
    required double rawKg,
    required String loadType,
    double? barWeightKg,
    List<double>? availablePlatesKg,
    List<double>? availableDumbbellsKg,
    double? machineIncrementKg,
  }) {
    if (!rawKg.isFinite || rawKg <= 0) return 0.0;
    return switch (loadType) {
      ExerciseLoadType.barbell => roundBarbellTotalKg(
        rawKg,
        barWeightKg: barWeightKg ?? defaultBarWeightKg,
        availablePlatesKg: availablePlatesKg ?? defaultBarbellPlatesKg,
      ),
      ExerciseLoadType.dumbbellPerHand ||
      ExerciseLoadType.dumbbellSingle => roundDumbbellKg(
        rawKg,
        availableDumbbellsKg: availableDumbbellsKg ?? defaultDumbbellWeightsKg,
      ),
      ExerciseLoadType.machine =>
        availableDumbbellsKg != null && availableDumbbellsKg.isNotEmpty
            ? roundDumbbellKg(
                rawKg,
                availableDumbbellsKg: availableDumbbellsKg,
              )
            : roundMachineLoadKg(
                rawKg,
                incrementKg: machineIncrementKg ?? defaultMachineIncrementKg,
              ),
      ExerciseLoadType.weightedBodyweight => roundMachineLoadKg(
        rawKg,
        incrementKg: machineIncrementKg ?? 1.25,
      ),
      _ => _cleanDouble(rawKg),
    };
  }

  /// Finds the smallest physically achievable total barbell weight (bar +
  /// symmetric plate pairs) that is >= [rawKg].
  static double roundBarbellTotalKg(
    double rawKg, {
    double barWeightKg = defaultBarWeightKg,
    List<double> availablePlatesKg = defaultBarbellPlatesKg,
  }) {
    final safeBar = barWeightKg > 0 ? barWeightKg : defaultBarWeightKg;
    if (rawKg <= safeBar + _epsilon) {
      return _cleanDouble(safeBar);
    }

    // Scale to quarter-kg units (0.25 kg resolution) for exact integer DP.
    const scale = 4;
    final pairUnits = availablePlatesKg
        .where((p) => p.isFinite && p > 0)
        .map((p) => (p * 2 * scale).round())
        .where((u) => u > 0)
        .toSet()
        .toList()
      ..sort();

    if (pairUnits.isEmpty) {
      return _cleanDouble(safeBar);
    }

    final extraKg = rawKg - safeBar;
    final neededUnits = ((extraKg * scale) - 1e-6).ceil();
    final maxPair = pairUnits.last;
    final limit = neededUnits + maxPair;

    final reachable = List<bool>.filled(limit + 1, false);
    reachable[0] = true;
    for (int u = 1; u <= limit; u++) {
      for (final step in pairUnits) {
        if (u >= step && reachable[u - step]) {
          reachable[u] = true;
          break;
        }
      }
    }

    for (int u = neededUnits; u <= limit; u++) {
      if (reachable[u]) {
        return _cleanDouble(safeBar + (u / scale));
      }
    }

    final minStepKg = pairUnits.first / scale;
    final steps = ((extraKg - _epsilon) / minStepKg).ceil();
    return _cleanDouble(safeBar + steps * minStepKg);
  }

  /// Picks the smallest available dumbbell weight >= [rawKg].
  /// Never silently rounds down to a weaker load.
  static double roundDumbbellKg(
    double rawKg, {
    List<double> availableDumbbellsKg = defaultDumbbellWeightsKg,
  }) {
    final weights = availableDumbbellsKg
        .where((w) => w.isFinite && w > 0)
        .toSet()
        .toList()
      ..sort();
    if (weights.isEmpty) {
      return roundMachineLoadKg(rawKg, incrementKg: 2.5);
    }
    for (final w in weights) {
      if (w + _epsilon >= rawKg) {
        return _cleanDouble(w);
      }
    }
    final maxW = weights.last;
    final step = weights.length >= 2 ? (maxW - weights[weights.length - 2]) : 2.5;
    final safeStep = step > 0 ? step : 2.5;
    final extraSteps = ((rawKg - maxW - _epsilon) / safeStep).ceil();
    return _cleanDouble(maxW + extraSteps * safeStep);
  }

  /// Rounds machine/cable resistance UP (ceiling) to the nearest increment.
  static double roundMachineLoadKg(
    double rawKg, {
    double incrementKg = defaultMachineIncrementKg,
  }) {
    final inc = incrementKg > 0 ? incrementKg : defaultMachineIncrementKg;
    final steps = math.max(1, ((rawKg - _epsilon) / inc).ceil());
    return _cleanDouble(steps * inc);
  }

  /// Rounds maximum allowed assistance DOWN (floor) to the largest achievable
  /// increment <= [rawAssistanceKg], never weakening the mastery requirement.
  static double roundMaxAssistanceKg({
    required double rawAssistanceKg,
    double? machineIncrementKg,
  }) {
    if (!rawAssistanceKg.isFinite || rawAssistanceKg <= 0) return 0.0;
    final inc = (machineIncrementKg != null && machineIncrementKg > 0)
        ? machineIncrementKg
        : defaultMachineIncrementKg;
    final steps = ((rawAssistanceKg + _epsilon) / inc).floor();
    return _cleanDouble(math.max(0, steps) * inc);
  }

  static List<double>? parseWeightListCsv(String? csv) {
    if (csv == null || csv.trim().isEmpty) return null;
    final parsed = csv
        .split(',')
        .map((part) => double.tryParse(part.trim()))
        .whereType<double>()
        .where((v) => v.isFinite && v > 0)
        .toList();
    return parsed.isEmpty ? null : parsed;
  }

  static String formatWeightListCsv(List<double> weights) =>
      weights.map(formatKg).join(', ');

  static String formatKg(double kg) {
    final clean = _cleanDouble(kg);
    if (clean == clean.roundToDouble()) {
      return clean.toInt().toString();
    }
    final s = clean.toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  static double _cleanDouble(double value) =>
      double.parse(value.toStringAsFixed(4));
}
