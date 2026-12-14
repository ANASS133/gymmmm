class TrackIds {
  static const homePushups = 'home_pushups';
  static const homePullups = 'home_pullups';
  static const gymLegs = 'gym_legs';
  static const gymPush = 'gym_push';
  static const gymPull = 'gym_pull';

  static const all = [homePushups, homePullups, gymLegs, gymPush, gymPull];

  static const homeTracks = [homePushups, homePullups];
  static const gymTracks = [gymLegs, gymPush, gymPull];

  static bool isValid(String id) => all.contains(id);

  static String defaultName(String id) => switch (id) {
    homePushups => 'Push-up Mastery',
    homePullups => 'Pull-up Mastery',
    gymLegs => 'Legs Mastery',
    gymPush => 'Push Mastery',
    gymPull => 'Pull Mastery',
    _ => id,
  };

  static String category(String id) => homeTracks.contains(id) ? 'home' : 'gym';
}

class LevelCompletionStatus {
  static const locked = 'locked';
  static const available = 'available';
  static const completed = 'completed';
  static const autoSkipped = 'auto_skipped';
}

class SetTargetRequirement {
  const SetTargetRequirement({
    this.targetReps,
    this.targetHoldSeconds,
    this.targetWeightKg,
    this.targetAssistanceKg,
    this.requiresWeight = false,
    this.requiresAssistance = false,
    this.baselineLoadPercent,
    this.assistanceReductionKg,
    this.assistanceVariation,
    this.isUnconfigured = false,
    this.loadStatus,
  });

  final int? targetReps;
  final int? targetHoldSeconds;
  final double? targetWeightKg;
  final double? targetAssistanceKg;
  final bool requiresWeight;
  final bool requiresAssistance;
  final double? baselineLoadPercent;
  final double? assistanceReductionKg;
  final String? assistanceVariation;
  final bool isUnconfigured;
  final String? loadStatus;

  Map<String, dynamic> toJson() => {
    if (targetReps != null) 'targetReps': targetReps,
    if (targetHoldSeconds != null) 'targetHoldSeconds': targetHoldSeconds,
    if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
    if (targetAssistanceKg != null) 'targetAssistanceKg': targetAssistanceKg,
    if (requiresWeight) 'requiresWeight': true,
    if (requiresAssistance) 'requiresAssistance': true,
    if (baselineLoadPercent != null)
      'baselineLoadPercent': baselineLoadPercent,
    if (assistanceReductionKg != null)
      'assistanceReductionKg': assistanceReductionKg,
    if (assistanceVariation != null)
      'assistanceVariation': assistanceVariation,
    if (isUnconfigured) 'isUnconfigured': true,
    if (loadStatus != null) 'loadStatus': loadStatus,
  };

  factory SetTargetRequirement.fromJson(Map<String, dynamic> json) {
    final targetReps = (json['targetReps'] ?? json['reps']) as int?;
    final targetHoldSeconds =
        (json['targetHoldSeconds'] ?? json['hold_seconds'] ?? json['holdSeconds'])
            as int?;
    final targetWeightKg =
        ((json['targetWeightKg'] ?? json['weight_kg'] ?? json['weightKg'])
                as num?)
            ?.toDouble();
    final targetAssistanceKg =
        ((json['targetAssistanceKg'] ??
                    json['assistance_kg'] ??
                    json['assistanceKg'])
                as num?)
            ?.toDouble();
    final baselineLoadPercent =
        (json['baselineLoadPercent'] as num?)?.toDouble();
    final assistanceReductionKg =
        (json['assistanceReductionKg'] as num?)?.toDouble();
    final assistanceVariation = json['assistanceVariation'] as String?;
    final isUnconfigured = (json['isUnconfigured'] as bool?) ??
        (json['is_unconfigured'] as bool?) ??
        false;
    final loadStatus = json['loadStatus'] as String?;

    return SetTargetRequirement(
      targetReps: targetReps,
      targetHoldSeconds: targetHoldSeconds,
      targetWeightKg: targetWeightKg,
      targetAssistanceKg: targetAssistanceKg,
      requiresWeight:
          (json['requiresWeight'] as bool?) ??
          (targetWeightKg != null || baselineLoadPercent != null || isUnconfigured),
      requiresAssistance:
          (json['requiresAssistance'] as bool?) ??
          (targetAssistanceKg != null || assistanceReductionKg != null),
      baselineLoadPercent: baselineLoadPercent,
      assistanceReductionKg: assistanceReductionKg,
      assistanceVariation: assistanceVariation,
      isUnconfigured: isUnconfigured,
      loadStatus: loadStatus,
    );
  }
}

class ExerciseTargetDefinition {
  const ExerciseTargetDefinition({
    required this.id,
    required this.name,
    required this.sets,
    this.targetReps,
    this.targetHoldSeconds,
    this.targetWeightKg,
    this.targetAssistanceKg,
    this.perSide = false,
    this.category = 'Strength',
    this.equipment = 'Bodyweight',
    this.notes = '',
    this.loadDescription,
    this.assistanceDescription,
    this.baselineLoadPercent,
    this.loadPerHand = false,
    this.assistanceReductionKg,
    this.assistanceVariation,
    this.setTargets,
    this.isUnconfigured = false,
    this.loadStatus,
  });

  final String id;
  final String name;
  final int sets;
  final int? targetReps;
  final int? targetHoldSeconds;
  final double? targetWeightKg;
  final double? targetAssistanceKg;
  final bool perSide;
  final String category;
  final String equipment;
  final String notes;
  final String? loadDescription;
  final String? assistanceDescription;
  final double? baselineLoadPercent;
  final bool loadPerHand;
  final double? assistanceReductionKg;
  final String? assistanceVariation;
  final List<SetTargetRequirement>? setTargets;
  final bool isUnconfigured;
  final String? loadStatus;

  bool get requiresWeight =>
      targetWeightKg != null ||
      baselineLoadPercent != null ||
      isUnconfigured ||
      (loadDescription?.isNotEmpty ?? false);
  bool get requiresAssistance =>
      targetAssistanceKg != null || assistanceReductionKg != null;

  /// Expands per-set target requirements, accounting for `perSide` (left + right).
  List<SetTargetRequirement> get expandedSetTargets {
    if (setTargets != null && setTargets!.isNotEmpty) {
      if (!perSide) return List<SetTargetRequirement>.unmodifiable(setTargets!);
      return List<SetTargetRequirement>.unmodifiable([
        for (final req in setTargets!) ...[req, req],
      ]);
    }
    final count = perSide ? sets * 2 : sets;
    final uniform = SetTargetRequirement(
      targetReps: targetReps,
      targetHoldSeconds: targetHoldSeconds,
      targetWeightKg: targetWeightKg,
      targetAssistanceKg: targetAssistanceKg,
      requiresWeight: requiresWeight,
      requiresAssistance: requiresAssistance,
      baselineLoadPercent: baselineLoadPercent,
      assistanceReductionKg: assistanceReductionKg,
      assistanceVariation: assistanceVariation,
      isUnconfigured: isUnconfigured,
      loadStatus: loadStatus,
    );
    return List<SetTargetRequirement>.filled(count, uniform);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sets': sets,
    if (targetReps != null) 'targetReps': targetReps,
    if (targetHoldSeconds != null) 'targetHoldSeconds': targetHoldSeconds,
    if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
    if (targetAssistanceKg != null) 'targetAssistanceKg': targetAssistanceKg,
    'perSide': perSide,
    'category': category,
    'equipment': equipment,
    if (notes.isNotEmpty) 'notes': notes,
    if (loadDescription != null) 'loadDescription': loadDescription,
    if (assistanceDescription != null)
      'assistanceDescription': assistanceDescription,
    if (isUnconfigured) 'isUnconfigured': true,
    if (loadStatus != null) 'loadStatus': loadStatus,
  };

  factory ExerciseTargetDefinition.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['exercise_id'] ?? json['exerciseId'] ?? '')
        .toString();
    final name =
        (json['name'] ?? json['exercise_name'] ?? json['exerciseName'] ?? id)
            .toString();
    final sets = (json['sets'] as num?)?.toInt() ?? 1;

    final targetMap = (json['target'] is Map<String, dynamic>)
        ? json['target'] as Map<String, dynamic>
        : json;

    final targetReps =
        (targetMap['targetReps'] ??
                targetMap['reps_per_set'] ??
                targetMap['reps'] ??
                json['targetReps'])
            as int?;
    final targetHoldSeconds =
        (targetMap['targetHoldSeconds'] ??
                targetMap['hold_seconds_per_set'] ??
                targetMap['hold_seconds'] ??
                json['targetHoldSeconds'])
            as int?;
    final perSide =
        (targetMap['perSide'] ??
                targetMap['per_side'] ??
                json['perSide'] ??
                json['per_side'] ??
                false)
            as bool;

    double? targetWeightKg;
    String? loadDescription;
    double? baselineLoadPercent;
    bool loadPerHand = false;
    bool isUnconfigured = false;
    String? loadStatus;
    final rawLoad =
        targetMap['load'] ??
        json['targetWeightKg'] ??
        json['target_weight_kg'] ??
        json['load'];
    if (rawLoad is num) {
      targetWeightKg = rawLoad.toDouble();
    } else if (rawLoad is Map<String, dynamic>) {
      final mode = rawLoad['mode']?.toString();
      loadStatus = rawLoad['status']?.toString();
      if (mode == 'absolute_added_kg') {
        targetWeightKg = (rawLoad['kg'] as num?)?.toDouble();
        if (targetWeightKg != null && targetWeightKg > 0) {
          loadDescription = '+$targetWeightKg kg';
        }
      } else if (mode == 'absolute_kg') {
        targetWeightKg = (rawLoad['kg'] as num?)?.toDouble();
        loadPerHand = rawLoad['dumbbell_per_hand'] == true;
        if (targetWeightKg != null && targetWeightKg > 0) {
          final kgStr = (targetWeightKg.truncateToDouble() == targetWeightKg)
              ? targetWeightKg.toInt().toString()
              : targetWeightKg.toString();
          final perHand = loadPerHand ? ' per hand' : '';
          loadDescription = '$kgStr kg$perHand';
        }
      } else if (mode == 'unconfigured' || mode == 'calibration_required') {
        isUnconfigured = true;
        loadDescription = 'Calibrate on equipment';
      } else if (mode == 'baseline_percentage') {
        baselineLoadPercent = (rawLoad['percent'] as num?)?.toDouble() ?? 100.0;
        loadPerHand = rawLoad['dumbbell_per_hand'] == true;
        final perHand = loadPerHand ? ' per hand' : '';
        final pctStr = baselineLoadPercent.toStringAsFixed(
          baselineLoadPercent.truncateToDouble() == baselineLoadPercent ? 0 : 1,
        );
        loadDescription = '$pctStr% baseline$perHand';
      }
    }

    double? targetAssistanceKg;
    String? assistanceDescription;
    double? assistanceReductionKg;
    String? assistanceVariation;
    final rawAssistance =
        targetMap['assistance'] ??
        json['targetAssistanceKg'] ??
        json['target_assistance_kg'] ??
        json['assistance'];
    if (rawAssistance is num) {
      targetAssistanceKg = rawAssistance.toDouble();
    } else if (rawAssistance is Map<String, dynamic>) {
      final mode = rawAssistance['mode']?.toString();
      if (mode == 'at_most_baseline_assistance') {
        final reduce = (rawAssistance['reduce_kg_optional'] as num?)
            ?.toDouble();
        assistanceReductionKg = reduce ?? 0.0;
        if (reduce != null && reduce > 0) {
          assistanceDescription = 'Baseline assist (-$reduce kg)';
        } else {
          assistanceDescription = 'Baseline assist';
        }
      } else if (mode == 'variation') {
        final rawVar = (rawAssistance['variation']?.toString() ?? '').trim();
        assistanceVariation = rawVar.isEmpty ? null : rawVar;
        assistanceDescription = rawVar.replaceAll('_', ' ');
      }
    }

    final rawSetTargets = targetMap['setTargets'] ??
        targetMap['set_targets'] ??
        json['setTargets'] ??
        json['set_targets'];
    final setTargets = rawSetTargets is List
        ? rawSetTargets
            .whereType<Map<String, dynamic>>()
            .map(SetTargetRequirement.fromJson)
            .toList()
        : null;

    final notes =
        (json['technique_note'] ?? json['techniqueNote'] ?? json['notes'] ?? '')
            .toString();
    final equipment =
        (json['equipment'] ?? _inferEquipment(id, name, rawLoad, rawAssistance))
            .toString();
    final category =
        (json['category'] ??
                _inferCategory(id, name, equipment, rawLoad, rawAssistance))
            .toString();

    return ExerciseTargetDefinition(
      id: id,
      name: name,
      sets: sets,
      targetReps: targetReps,
      targetHoldSeconds: targetHoldSeconds,
      targetWeightKg: targetWeightKg,
      targetAssistanceKg: targetAssistanceKg,
      perSide: perSide,
      category: category,
      equipment: equipment,
      notes: notes,
      loadDescription: loadDescription ?? json['loadDescription'] as String?,
      assistanceDescription:
          assistanceDescription ?? json['assistanceDescription'] as String?,
      baselineLoadPercent: baselineLoadPercent,
      loadPerHand: loadPerHand,
      assistanceReductionKg: assistanceReductionKg,
      assistanceVariation: assistanceVariation,
      setTargets: setTargets,
    );
  }

  static String _inferEquipment(
    String id,
    String name,
    Object? load,
    Object? assistance,
  ) {
    final value = '$id $name'.toLowerCase();
    final isVariationAssistance =
        assistance is Map<String, dynamic> &&
        assistance['mode']?.toString() == 'variation';
    if (isVariationAssistance ||
        value.contains('foot_assisted') ||
        value.contains('foot-assisted') ||
        value.contains('foot assisted') ||
        value.contains('band_assisted') ||
        value.contains('band-assisted') ||
        value.contains('band assisted')) {
      if (value.contains('pullup') ||
          value.contains('pull-up') ||
          value.contains('muscleup') ||
          value.contains('muscle-up')) {
        return 'Pull-up bar';
      }
      return 'Bodyweight';
    }
    if (assistance != null) {
      return 'Assisted machine';
    }
    if (load != null) {
      final perHandLoad =
          load is Map<String, dynamic> && load['dumbbell_per_hand'] == true;
      if (perHandLoad ||
          value.contains('dumbbell') ||
          value.contains('goblet') ||
          value.contains('biceps') ||
          value.contains('hammer curl') ||
          value.contains('hammer_curl') ||
          value.contains('lateral raise') ||
          value.contains('rear delt') ||
          value.contains('fly') ||
          value.contains('split_squat') ||
          value.contains('split squat') ||
          value.contains('single_leg_rdl') ||
          value.contains('single-leg rdl') ||
          value.contains('walking_lunge') ||
          value.contains('walking lunge')) {
        return 'Dumbbells';
      }
      if (value.contains('barbell') ||
          value.contains('deadlift') ||
          value.contains('back_squat') ||
          value.contains('back squat') ||
          value.contains('overhead_press') ||
          value.contains('overhead press') ||
          value.contains('hip_thrust') ||
          value.contains('hip thrust')) {
        return 'Barbell';
      }
      if (value.contains('cable') ||
          value.contains('pulldown') ||
          value.contains('face pull') ||
          value.contains('pushdown')) {
        return 'Cable machine';
      }
      return 'Machine';
    }
    if (value.contains('hang') ||
        value.contains('pullup') ||
        value.contains('pull-up')) {
      return 'Pull-up bar';
    }
    if (value.contains('dip')) return 'Dip station';
    return 'Bodyweight';
  }

  static String _inferCategory(
    String id,
    String name,
    String equipment,
    Object? load,
    Object? assistance,
  ) {
    final value = '$id $name'.toLowerCase();
    final isVariationAssistance =
        assistance is Map<String, dynamic> &&
        assistance['mode']?.toString() == 'variation';
    if (isVariationAssistance ||
        value.contains('foot_assisted') ||
        value.contains('foot-assisted') ||
        value.contains('foot assisted')) {
      return 'Calisthenics';
    }
    if (load == null &&
        equipment != 'Assisted machine' &&
        (equipment == 'Bodyweight' ||
            equipment == 'Pull-up bar' ||
            equipment == 'Dip station')) {
      return 'Calisthenics';
    }
    return 'Strength';
  }

  String get targetSummary {
    final parts = <String>[
      '$sets ${sets == 1 ? 'set' : 'sets'}',
      if (targetReps != null) '$targetReps reps',
      if (targetHoldSeconds != null) '${targetHoldSeconds}s hold',
      if (targetWeightKg != null && targetWeightKg! > 0)
        '+$targetWeightKg kg'
      else if (loadDescription != null && loadDescription!.isNotEmpty)
        loadDescription!,
      if (targetAssistanceKg != null && targetAssistanceKg! > 0)
        'max $targetAssistanceKg kg assist'
      else if (assistanceDescription != null &&
          assistanceDescription!.isNotEmpty)
        assistanceDescription!,
      if (perSide) 'each side',
    ];
    return parts.join(' • ');
  }
}

class LevelDefinition {
  const LevelDefinition({
    required this.id,
    required this.number,
    required this.sectionId,
    required this.title,
    this.description = '',
    required this.exercises,
  });

  final String id;
  final int number;
  final String sectionId;
  final String title;
  final String description;
  final List<ExerciseTargetDefinition> exercises;

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'sectionId': sectionId,
    'title': title,
    if (description.isNotEmpty) 'description': description,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };

  factory LevelDefinition.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'] as List<dynamic>? ?? [];
    final id = (json['id'] ?? '').toString();
    final number =
        (json['number'] ?? json['level_number'] ?? json['levelNumber'] as num?)
            ?.toInt() ??
        1;
    final sectionId = (json['sectionId'] ?? json['section_id'] ?? '')
        .toString();
    final title = (json['title'] ?? json['name'] ?? 'Level $number').toString();
    final description =
        (json['description'] ?? json['focus'] ?? json['notes'] ?? '')
            .toString();

    return LevelDefinition(
      id: id,
      number: number,
      sectionId: sectionId,
      title: title,
      description: description,
      exercises: rawExercises
          .map(
            (e) => ExerciseTargetDefinition.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class SectionDefinition {
  const SectionDefinition({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.order,
    required this.levelStart,
    required this.levelEnd,
  });

  final String id;
  final String title;
  final String subtitle;
  final int order;
  final int levelStart;
  final int levelEnd;

  int get levelCount => (levelEnd - levelStart) + 1;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (subtitle.isNotEmpty) 'subtitle': subtitle,
    'order': order,
    'levelStart': levelStart,
    'levelEnd': levelEnd,
  };

  factory SectionDefinition.fromJson(
    Map<String, dynamic> json, [
    int defaultOrder = 1,
  ]) {
    final id = (json['id'] ?? '').toString();
    final title = (json['title'] ?? '').toString();
    final subtitle = (json['subtitle'] ?? '').toString();
    final order = (json['order'] as num?)?.toInt() ?? defaultOrder;
    final levelStart =
        (json['levelStart'] ?? json['start_level'] ?? json['start'] as num?)
            ?.toInt() ??
        1;
    final levelEnd =
        (json['levelEnd'] ?? json['end_level'] ?? json['end'] as num?)
            ?.toInt() ??
        levelStart;

    return SectionDefinition(
      id: id,
      title: title,
      subtitle: subtitle,
      order: order,
      levelStart: levelStart,
      levelEnd: levelEnd,
    );
  }
}

class TrackDefinition {
  const TrackDefinition({
    required this.schemaVersion,
    required this.trackId,
    required this.trackName,
    required this.category,
    required this.version,
    required this.sections,
    required this.levels,
  });

  final int schemaVersion;
  final String trackId;
  final String trackName;
  final String category;
  final int version;
  final List<SectionDefinition> sections;
  final List<LevelDefinition> levels;

  LevelDefinition? getLevelByNumber(int number) =>
      levels.where((l) => l.number == number).firstOrNull;

  LevelDefinition? getLevelById(String id) =>
      levels.where((l) => l.id == id).firstOrNull;

  List<LevelDefinition> getLevelsForSection(SectionDefinition section) {
    final byId = levels.where((l) => l.sectionId == section.id).toList();
    if (byId.isNotEmpty) {
      return byId..sort((a, b) => a.number.compareTo(b.number));
    }
    return levels
        .where(
          (l) =>
              l.number >= section.levelStart && l.number <= section.levelEnd,
        )
        .toList()
      ..sort((a, b) => a.number.compareTo(b.number));
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'trackId': trackId,
    'trackName': trackName,
    'category': category,
    'version': version,
    'sections': sections.map((s) => s.toJson()).toList(),
    'levels': levels.map((l) => l.toJson()).toList(),
  };

  factory TrackDefinition.fromJson(Map<String, dynamic> json) {
    final trackId = (json['trackId'] ?? json['track_id'] ?? '').toString();
    final trackName =
        (json['trackName'] ??
                json['track_name'] ??
                json['title'] ??
                TrackIds.defaultName(trackId))
            .toString();
    final category =
        (json['category'] ?? json['environment'] ?? TrackIds.category(trackId))
            .toString();

    int version = 1;
    if (json['version'] is int) {
      version = json['version'] as int;
    } else if (json['program_version'] != null) {
      final semver = json['program_version'].toString();
      final major = int.tryParse(semver.split('.').first);
      version = major ?? 1;
    } else if (json['schema_version'] is int) {
      version = json['schema_version'] as int;
    }

    final rawSections = json['sections'] as List<dynamic>? ?? [];
    final rawLevels = json['levels'] as List<dynamic>? ?? [];

    return TrackDefinition(
      schemaVersion:
          json['schemaVersion'] as int? ?? json['schema_version'] as int? ?? 1,
      trackId: trackId,
      trackName: trackName,
      category: category,
      version: version,
      sections: rawSections
          .asMap()
          .entries
          .map(
            (e) => SectionDefinition.fromJson(
              e.value as Map<String, dynamic>,
              e.key + 1,
            ),
          )
          .toList(),
      levels: rawLevels
          .map((l) => LevelDefinition.fromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LevelEvaluationResult {
  const LevelEvaluationResult({
    required this.isPassed,
    this.failureReason,
    required this.exerciseResults,
    this.completedLevelNumber,
    this.autoSkippedLevelNumbers = const [],
    this.nextUnlockedLevelNumber,
    this.trackCompleted = false,
    this.attemptId,
    this.sessionId,
  });

  final bool isPassed;
  final String? failureReason;
  final List<ExerciseEvaluationDetail> exerciseResults;
  final int? completedLevelNumber;
  final List<int> autoSkippedLevelNumbers;
  final int? nextUnlockedLevelNumber;
  final bool trackCompleted;
  final int? attemptId;
  final int? sessionId;
}

class SmartSkipEvaluation {
  const SmartSkipEvaluation({
    required this.currentLevelResult,
    required this.autoSkippedLevels,
    this.nextUnlockedLevel,
    this.stoppedReason,
  });

  final LevelEvaluationResult currentLevelResult;
  final List<LevelDefinition> autoSkippedLevels;
  final LevelDefinition? nextUnlockedLevel;
  final String? stoppedReason;
}

class ExerciseEvaluationDetail {
  const ExerciseEvaluationDetail({
    required this.exerciseName,
    required this.isPassed,
    required this.completedSets,
    required this.requiredSets,
    this.notes,
  });

  final String exerciseName;
  final bool isPassed;
  final int completedSets;
  final int requiredSets;
  final String? notes;
}
