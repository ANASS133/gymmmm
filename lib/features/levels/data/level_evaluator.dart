import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';
import '../../workout/data/exercise_swap_catalog.dart';
import 'gym_weight_progression.dart';
import 'level_models.dart';

class LevelEvaluator {
  static LevelEvaluationResult evaluate({
    required LevelDefinition level,
    required List<SessionExercise> exercises,
    required List<SessionSet> sets,
    required bool isFinished,
    required bool isAbandoned,
    Map<String, ExerciseTargetDefinition>? referenceTargetsByExerciseId,
  }) {
    if (isAbandoned) {
      return const LevelEvaluationResult(
        isPassed: false,
        failureReason: 'Attempt was abandoned.',
        exerciseResults: [],
      );
    }

    if (!isFinished) {
      return const LevelEvaluationResult(
        isPassed: false,
        failureReason: 'Workout attempt is still in progress.',
        exerciseResults: [],
      );
    }

    final isCandidateSkip = referenceTargetsByExerciseId != null;
    final details = <ExerciseEvaluationDetail>[];
    bool levelPassed = true;
    String? firstFailureReason;

    for (final targetEx in level.exercises) {
      final matchingExercises = _matchingSessionExercises(
        targetEx,
        exercises,
        allowApprovedSwap: !isCandidateSkip,
      );
      final requiredTargets = targetEx.expandedSetTargets;

      if (matchingExercises.isEmpty) {
        levelPassed = false;
        firstFailureReason ??= 'Missing required exercise: ${targetEx.name}';
        details.add(
          ExerciseEvaluationDetail(
            exerciseName: targetEx.name,
            isPassed: false,
            completedSets: 0,
            requiredSets: requiredTargets.length,
            notes: 'Exercise was not logged in this session',
          ),
        );
        continue;
      }

      final positionByExerciseId = {
        for (final ex in matchingExercises) ex.id: ex.position,
      };
      final matchingIds = positionByExerciseId.keys.toSet();

      // Only explicitly completed sets in this same session count.
      final completedSets =
          sets
              .where(
                (s) =>
                    matchingIds.contains(s.sessionExerciseId) && s.isCompleted,
              )
              .toList()
            ..sort((a, b) {
              final exPosCmp = (positionByExerciseId[a.sessionExerciseId] ?? 0)
                  .compareTo(positionByExerciseId[b.sessionExerciseId] ?? 0);
              if (exPosCmp != 0) return exPosCmp;
              final setPosCmp = a.position.compareTo(b.position);
              if (setPosCmp != 0) return setPosCmp;
              return a.id.compareTo(b.id);
            });

      final referenceTarget = referenceTargetsByExerciseId?[targetEx.id];
      final isApprovedSwap =
          !isCandidateSkip &&
          matchingExercises.any((e) {
            final swap = ExerciseSwapInfo.tryParse(e.notes);
            return swap != null && swap.isApproved;
          });

      final matchResult = _matchSetsDeterministically(
        requiredTargets: requiredTargets,
        actualSets: completedSets,
        isCandidateSkip: isCandidateSkip,
        referenceTarget: referenceTarget,
        isApprovedSwap: isApprovedSwap,
      );

      final exPassed = matchResult.matchedCount == requiredTargets.length;
      if (!exPassed) {
        levelPassed = false;
        final reason = matchResult.failureNotes.isNotEmpty
            ? '${targetEx.name}: ${matchResult.failureNotes.join(', ')}'
            : '${targetEx.name}: completed ${matchResult.matchedCount} of ${requiredTargets.length} required sets';
        firstFailureReason ??= reason;
      }

      details.add(
        ExerciseEvaluationDetail(
          exerciseName: targetEx.name,
          isPassed: exPassed,
          completedSets: matchResult.matchedCount,
          requiredSets: requiredTargets.length,
          notes: matchResult.failureNotes.isEmpty
              ? null
              : matchResult.failureNotes.join('; '),
        ),
      );
    }

    return LevelEvaluationResult(
      isPassed: levelPassed,
      failureReason: firstFailureReason,
      exerciseResults: details,
      completedLevelNumber: levelPassed ? level.number : null,
    );
  }

  /// Evaluates the current level first, then sequentially checks consecutive
  /// subsequent levels in the same track using the exact same workout attempt.
  /// Stops immediately at the first level that fails validation or has missing
  /// exercise evidence.
  static SmartSkipEvaluation evaluateSmartSkip({
    required TrackDefinition track,
    required LevelDefinition currentLevel,
    required List<SessionExercise> exercises,
    required List<SessionSet> sets,
    required bool isFinished,
    required bool isAbandoned,
    Map<String, ExerciseBaseline>? baselines,
  }) {
    final currentResult = evaluate(
      level: currentLevel,
      exercises: exercises,
      sets: sets,
      isFinished: isFinished,
      isAbandoned: isAbandoned,
    );

    if (!currentResult.isPassed) {
      return SmartSkipEvaluation(
        currentLevelResult: currentResult,
        autoSkippedLevels: const [],
        nextUnlockedLevel: null,
        stoppedReason: currentResult.failureReason,
      );
    }

    final referenceByExerciseId = {
      for (final ex in currentLevel.exercises) ex.id: ex,
    };

    final maxLevelNumber = track.levels.isEmpty
        ? currentLevel.number
        : track.levels.map((l) => l.number).reduce((a, b) => a > b ? a : b);

    final skipped = <LevelDefinition>[];
    LevelDefinition? nextUnlocked;
    String? stoppedReason;

    for (
      int candidateNumber = currentLevel.number + 1;
      candidateNumber <= maxLevelNumber;
      candidateNumber++
    ) {
      final candidate = track.getLevelByNumber(candidateNumber);
      if (candidate == null) break;

      var candidateToEvaluate = candidate;
      if (baselines != null) {
        final resolved = GymWeightProgression.resolveLevel(
          candidate,
          baselines,
        );
        if (!resolved.hasAllRequiredBaselines) {
          final missingNames = resolved.missingBaselineExercises
              .map((e) => e.name)
              .join(', ');
          nextUnlocked = candidate;
          stoppedReason = 'Missing baseline for: $missingNames';
          break;
        }
        candidateToEvaluate = resolved.toConcreteLevel();
      }

      final candidateEval = evaluate(
        level: candidateToEvaluate,
        exercises: exercises,
        sets: sets,
        isFinished: isFinished,
        isAbandoned: isAbandoned,
        referenceTargetsByExerciseId: referenceByExerciseId,
      );

      if (candidateEval.isPassed) {
        skipped.add(candidate);
      } else {
        nextUnlocked = candidate;
        stoppedReason = candidateEval.failureReason;
        break;
      }
    }

    final trackCompleted =
        nextUnlocked == null &&
        (skipped.isNotEmpty ? skipped.last.number : currentLevel.number) >=
            maxLevelNumber;

    return SmartSkipEvaluation(
      currentLevelResult: LevelEvaluationResult(
        isPassed: true,
        failureReason: null,
        exerciseResults: currentResult.exerciseResults,
        completedLevelNumber: currentLevel.number,
        autoSkippedLevelNumbers: skipped.map((l) => l.number).toList(),
        nextUnlockedLevelNumber: nextUnlocked?.number,
        trackCompleted: trackCompleted,
      ),
      autoSkippedLevels: skipped,
      nextUnlockedLevel: nextUnlocked,
      stoppedReason: stoppedReason,
    );
  }

  /// Strict exercise matching:
  /// 1. Prefer exact match on stable `masteryExerciseId` (`exercise_id`).
  /// 2. If [allowApprovedSwap] is true, allow exercises with an approved substitution tag.
  /// 3. Only when `masteryExerciseId` is absent (legacy sessions/fixtures),
  ///    allow exact normalized name equality. Never use substring matching.
  static List<SessionExercise> _matchingSessionExercises(
    ExerciseTargetDefinition targetEx,
    List<SessionExercise> exercises, {
    bool allowApprovedSwap = false,
  }) {
    final targetId = targetEx.id.trim();
    if (targetId.isNotEmpty) {
      final idMatches = exercises
          .where(
            (e) =>
                e.masteryExerciseId != null &&
                e.masteryExerciseId!.trim().isNotEmpty &&
                ExerciseIdentity.canonicalId(e) ==
                    ExerciseIdentity.definitionId(targetId, targetEx.name),
          )
          .toList();
      if (idMatches.isNotEmpty) {
        return idMatches;
      }

      if (allowApprovedSwap) {
        final swappedMatches = exercises.where((e) {
          final swap = ExerciseSwapInfo.tryParse(e.notes);
          if (swap == null || !swap.isApproved) return false;
          return swap.originalMasteryId == targetId ||
              _normalize(swap.originalName) == _normalize(targetEx.name);
        }).toList();
        if (swappedMatches.isNotEmpty) {
          return swappedMatches;
        }
      }
    }

    final normTarget = _normalize(targetEx.name);
    return exercises
        .where(
          (e) =>
              (e.masteryExerciseId == null ||
                  e.masteryExerciseId!.trim().isEmpty) &&
              (_normalize(e.name) == normTarget ||
                  (ExerciseIdentity.forName(targetEx.name) != null &&
                      ExerciseIdentity.canonicalId(e) ==
                          ExerciseIdentity.definitionId(
                            targetEx.id,
                            targetEx.name,
                          ))),
        )
        .toList();
  }

  /// Deterministic one-to-one matching (Kuhn's maximum bipartite matching)
  /// between required set targets and completed actual sets so that no actual
  /// set is ever reused twice, even when set targets are heterogeneous.
  static _SetMatchingResult _matchSetsDeterministically({
    required List<SetTargetRequirement> requiredTargets,
    required List<SessionSet> actualSets,
    required bool isCandidateSkip,
    required ExerciseTargetDefinition? referenceTarget,
    bool isApprovedSwap = false,
  }) {
    final reqCount = requiredTargets.length;
    final actualCount = actualSets.length;

    // Build deterministic adjacency list: for each required target r,
    // which actual set indices a satisfy r.
    final adj = List<List<int>>.generate(reqCount, (_) => <int>[]);
    final perSetFailureNotes = <String>[];

    // Check if all required targets are identical (uniform sets) for clearer
    // per-set failure reporting when a set fails.
    final isUniform =
        reqCount <= 1 ||
        requiredTargets.every((t) => _sameRequirement(t, requiredTargets[0]));

    for (int r = 0; r < reqCount; r++) {
      final req = requiredTargets[r];
      for (int a = 0; a < actualCount; a++) {
        final failure = _validateSetAgainstTarget(
          actual: actualSets[a],
          setNumber: a + 1,
          req: req,
          isCandidateSkip: isCandidateSkip,
          referenceTarget: referenceTarget,
          isApprovedSwap: isApprovedSwap,
        );
        if (failure == null) {
          adj[r].add(a);
        } else if (isUniform && r == 0) {
          perSetFailureNotes.add(failure);
        }
      }
    }

    // matchActualToReq[a] = index of required target matched to actual set a, or -1.
    final matchActualToReq = List<int>.filled(actualCount, -1);

    bool tryAssign(int r, List<bool> visitedActual) {
      for (final a in adj[r]) {
        if (visitedActual[a]) continue;
        visitedActual[a] = true;
        if (matchActualToReq[a] == -1 ||
            tryAssign(matchActualToReq[a], visitedActual)) {
          matchActualToReq[a] = r;
          return true;
        }
      }
      return false;
    }

    int matched = 0;
    for (int r = 0; r < reqCount; r++) {
      final visited = List<bool>.filled(actualCount, false);
      if (tryAssign(r, visited)) {
        matched++;
      }
    }

    final failureNotes = <String>[];
    if (matched < reqCount) {
      if (isUniform && perSetFailureNotes.isNotEmpty) {
        failureNotes.addAll(perSetFailureNotes);
      } else if (!isUniform) {
        failureNotes.add('matched $matched of $reqCount required set targets');
      }
    }

    return _SetMatchingResult(
      matchedCount: matched,
      failureNotes: failureNotes,
    );
  }

  static bool _sameRequirement(
    SetTargetRequirement a,
    SetTargetRequirement b,
  ) =>
      a.targetReps == b.targetReps &&
      a.targetHoldSeconds == b.targetHoldSeconds &&
      a.targetWeightKg == b.targetWeightKg &&
      a.targetAssistanceKg == b.targetAssistanceKg &&
      a.requiresWeight == b.requiresWeight &&
      a.requiresAssistance == b.requiresAssistance &&
      a.baselineLoadPercent == b.baselineLoadPercent &&
      a.assistanceReductionKg == b.assistanceReductionKg &&
      a.assistanceVariation == b.assistanceVariation;

  /// Returns `null` if [actual] satisfies [req], or a concise failure message.
  static String? _validateSetAgainstTarget({
    required SessionSet actual,
    required int setNumber,
    required SetTargetRequirement req,
    required bool isCandidateSkip,
    required ExerciseTargetDefinition? referenceTarget,
    bool isApprovedSwap = false,
  }) {
    if (!actual.isCompleted) {
      return 'Set $setNumber: incomplete';
    }

    // 1. Reps check
    final requiredReps = isApprovedSwap
        ? (actual.targetReps ?? req.targetReps)
        : req.targetReps;
    if (requiredReps != null) {
      final reps = actual.reps ?? 0;
      if (reps < requiredReps) {
        return 'Set $setNumber: $reps/$requiredReps reps';
      }
    }

    // 2. Hold duration check
    final requiredHold = isApprovedSwap
        ? (actual.targetHoldSeconds ?? req.targetHoldSeconds)
        : req.targetHoldSeconds;
    if (requiredHold != null) {
      final hold = actual.holdSeconds ?? 0;
      if (hold < requiredHold) {
        return 'Set $setNumber: ${hold}s/${requiredHold}s hold';
      }
    }

    // 3. Weight load check
    final targetWeight = isApprovedSwap
        ? actual.targetWeightKg
        : req.targetWeightKg;
    final requiresWeight = isApprovedSwap
        ? (actual.targetWeightKg != null)
        : req.requiresWeight;

    if (requiresWeight) {
      final weight = actual.weightKg;
      if (!isApprovedSwap &&
          req.isUnconfigured &&
          (weight == null || weight <= 0)) {
        return 'Set $setNumber: Calibrate and record working weight on equipment';
      }
      if (weight == null ||
          weight <= 0 ||
          (targetWeight != null && targetWeight > 0 && weight < targetWeight)) {
        return targetWeight != null && targetWeight > 0
            ? 'Set $setNumber: ${weight ?? 0}kg/${targetWeight}kg load'
            : 'Set $setNumber: record a positive working weight';
      }
      if (isCandidateSkip &&
          req.baselineLoadPercent != null &&
          (targetWeight == null || targetWeight <= 0)) {
        final refPercent = referenceTarget?.baselineLoadPercent;
        if (refPercent == null || req.baselineLoadPercent! > refPercent) {
          return 'Set $setNumber: requires ${req.baselineLoadPercent}% baseline load';
        }
      }
    }

    // 4. Assistance check (less assistance is harder; actual cannot exceed target)
    if (req.requiresAssistance) {
      final assistance = actual.assistanceKg;
      final targetAssistance = req.targetAssistanceKg;
      if (assistance == null ||
          assistance < 0 ||
          (targetAssistance != null && assistance > targetAssistance)) {
        return targetAssistance != null
            ? 'Set $setNumber: ${assistance ?? 0}kg assist exceeds allowed ${targetAssistance}kg'
            : 'Set $setNumber: record assistance used';
      }
      if (isCandidateSkip &&
          req.assistanceReductionKg != null &&
          targetAssistance == null) {
        final refReduction = referenceTarget?.assistanceReductionKg;
        if (refReduction == null || req.assistanceReductionKg! > refReduction) {
          return 'Set $setNumber: requires greater assistance reduction (-${req.assistanceReductionKg}kg)';
        }
      }
      if (isCandidateSkip &&
          req.assistanceVariation != referenceTarget?.assistanceVariation) {
        return 'Set $setNumber: assistance variation mismatch';
      }
    } else {
      if (isCandidateSkip &&
          req.assistanceVariation != referenceTarget?.assistanceVariation) {
        return 'Set $setNumber: assistance variation mismatch';
      }
      // Unassisted target must not be satisfied by a machine-assisted set.
      final assistance = actual.assistanceKg;
      if (assistance != null && assistance > 0) {
        return 'Set $setNumber: assistance (${assistance}kg) not allowed for unassisted target';
      }
    }

    return null;
  }

  static String _normalize(String text) => text
      .toLowerCase()
      .replaceAll('-', ' ')
      .replaceAll('_', ' ')
      .replaceAll('(', '')
      .replaceAll(')', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class _SetMatchingResult {
  const _SetMatchingResult({
    required this.matchedCount,
    required this.failureNotes,
  });

  final int matchedCount;
  final List<String> failureNotes;
}
