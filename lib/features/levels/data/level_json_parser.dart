import 'dart:convert';

import 'level_models.dart';

class LevelValidationException implements Exception {
  LevelValidationException(this.message, [this.details]);
  final String message;
  final String? details;

  @override
  String toString() => details == null
      ? 'LevelValidationException: $message'
      : '$message ($details)';
}

class LevelJsonParser {
  static TrackDefinition parse(
    String jsonString, {
    bool requireComplete = false,
  }) {
    dynamic decoded;
    try {
      decoded = jsonDecode(jsonString);
    } catch (e) {
      throw LevelValidationException('Invalid JSON formatting', e.toString());
    }

    if (decoded is! Map<String, dynamic>) {
      throw LevelValidationException('Root JSON must be an object');
    }

    final trackId = decoded['trackId'] ?? decoded['track_id'];
    if (trackId is! String || !TrackIds.isValid(trackId)) {
      throw LevelValidationException(
        'Unknown or invalid trackId: "$trackId". Expected one of: ${TrackIds.all.join(', ')}',
      );
    }

    final category = decoded['category'] ?? decoded['environment'];
    final expectedCategory = TrackIds.category(trackId);
    if (category is! String || category != expectedCategory) {
      throw LevelValidationException(
        'Mismatching category for track "$trackId". Expected: "$expectedCategory", got: "$category"',
      );
    }

    final trackName =
        decoded['trackName'] ?? decoded['track_name'] ?? decoded['title'];
    if (trackName is! String || trackName.trim().isEmpty) {
      throw LevelValidationException('Missing or empty trackName');
    }

    final rawSections = decoded['sections'];
    if (rawSections is! List || rawSections.isEmpty) {
      throw LevelValidationException('Track must define at least one section');
    }

    final rawLevels = decoded['levels'];
    if (rawLevels is! List) {
      throw LevelValidationException('Track must define a "levels" list');
    }

    if (requireComplete && rawLevels.length != 80) {
      throw LevelValidationException(
        'Complete track must contain exactly 80 levels, found ${rawLevels.length}',
      );
    }

    // 1. Validate sections
    final sectionIds = <String>{};
    final sections = <SectionDefinition>[];
    for (int i = 0; i < rawSections.length; i++) {
      final s = rawSections[i];
      if (s is! Map<String, dynamic>) {
        throw LevelValidationException(
          'Section at index $i is not a valid object',
        );
      }
      final secId = s['id'];
      if (secId is! String || secId.trim().isEmpty) {
        throw LevelValidationException(
          'Section at index $i has missing or empty id',
        );
      }
      if (!sectionIds.add(secId)) {
        throw LevelValidationException(
          'Duplicate section ID detected: "$secId"',
        );
      }

      final start = (s['levelStart'] ?? s['start_level'] ?? s['start']) as int?;
      final end = (s['levelEnd'] ?? s['end_level'] ?? s['end']) as int?;
      if (start == null || end == null || start < 1 || end < start) {
        throw LevelValidationException(
          'Section "$secId" has invalid level boundaries: start=$start, end=$end',
        );
      }

      sections.add(SectionDefinition.fromJson(s, i + 1));
    }

    // 2. Validate levels
    final levelIds = <String>{};
    final levels = <LevelDefinition>[];
    int expectedNumber = 1;

    for (int i = 0; i < rawLevels.length; i++) {
      final l = rawLevels[i];
      if (l is! Map<String, dynamic>) {
        throw LevelValidationException(
          'Level at index $i is not a valid object',
        );
      }

      final lvlId = l['id'];
      if (lvlId is! String || lvlId.trim().isEmpty) {
        throw LevelValidationException(
          'Level at index $i has missing or empty id',
        );
      }
      if (!levelIds.add(lvlId)) {
        throw LevelValidationException('Duplicate level ID detected: "$lvlId"');
      }

      final lvlNumber = l['number'] ?? l['level_number'] ?? l['levelNumber'];
      if (lvlNumber is! int) {
        throw LevelValidationException(
          'Level "$lvlId" is missing integer "number"',
        );
      }
      if (lvlNumber != expectedNumber) {
        throw LevelValidationException(
          'Non-sequential level numbering at index $i: expected level $expectedNumber, got $lvlNumber',
        );
      }
      expectedNumber++;

      final sectionId = l['sectionId'] ?? l['section_id'];
      if (sectionId is! String || !sectionIds.contains(sectionId)) {
        throw LevelValidationException(
          'Level "$lvlId" references non-existent section: "$sectionId"',
        );
      }

      // Check level falls within declared section bounds
      final parentSection = sections.firstWhere((sec) => sec.id == sectionId);
      if (lvlNumber < parentSection.levelStart ||
          lvlNumber > parentSection.levelEnd) {
        throw LevelValidationException(
          'Level $lvlNumber is out of declared bounds for section "$sectionId" (${parentSection.levelStart}..${parentSection.levelEnd})',
        );
      }

      final rawExercises = l['exercises'];
      if (rawExercises is! List || rawExercises.isEmpty) {
        throw LevelValidationException(
          'Level "$lvlId" must contain at least one exercise',
        );
      }

      final exerciseIds = <String>{};
      final exerciseNames = <String>{};
      final exercises = <ExerciseTargetDefinition>[];

      for (int j = 0; j < rawExercises.length; j++) {
        final e = rawExercises[j];
        if (e is! Map<String, dynamic>) {
          throw LevelValidationException(
            'Exercise at index $j in level "$lvlId" is invalid',
          );
        }

        final exId = e['id'] ?? e['exercise_id'] ?? e['exerciseId'];
        if (exId is! String || exId.trim().isEmpty) {
          throw LevelValidationException(
            'Exercise at index $j in level "$lvlId" has empty id',
          );
        }
        if (!exerciseIds.add(exId)) {
          throw LevelValidationException(
            'Duplicate exercise ID "$exId" in level "$lvlId"',
          );
        }

        final exName = e['name'] ?? e['exercise_name'] ?? e['exerciseName'];
        if (exName is! String || exName.trim().isEmpty) {
          throw LevelValidationException(
            'Exercise "$exId" in level "$lvlId" has an empty name',
          );
        }
        final normalizedName = _normalizeName(exName);
        if (!exerciseNames.add(normalizedName)) {
          throw LevelValidationException(
            'Level "$lvlId" contains duplicate exercise name "$exName"',
          );
        }

        final sets = e['sets'];
        if (sets is! int || sets < 1) {
          throw LevelValidationException(
            'Exercise "$exId" in level "$lvlId" must have sets >= 1 (got: $sets)',
          );
        }

        final targetMap = (e['target'] is Map<String, dynamic>)
            ? e['target'] as Map<String, dynamic>
            : e;

        final rawReps =
            targetMap['targetReps'] ??
            targetMap['reps_per_set'] ??
            targetMap['reps'] ??
            e['targetReps'];
        final rawHold =
            targetMap['targetHoldSeconds'] ??
            targetMap['hold_seconds_per_set'] ??
            targetMap['hold_seconds'] ??
            e['targetHoldSeconds'];
        if ((rawReps != null && rawReps is! int) ||
            (rawHold != null && rawHold is! int)) {
          throw LevelValidationException(
            'Exercise "$exId" in level "$lvlId" must use integer reps and hold seconds',
          );
        }
        final reps = rawReps as int?;
        final hold = rawHold as int?;
        if ((reps == null || reps <= 0) && (hold == null || hold <= 0)) {
          throw LevelValidationException(
            'Exercise "$exId" in level "$lvlId" must define targetReps > 0 or targetHoldSeconds > 0',
          );
        }

        _validateLoad(exId, lvlId, e, targetMap);
        _validateAssistance(exId, lvlId, e, targetMap);

        final perSide =
            targetMap['perSide'] ??
            targetMap['per_side'] ??
            e['perSide'] ??
            e['per_side'];
        if (perSide != null && perSide is! bool) {
          throw LevelValidationException(
            'Exercise "$exId" in level "$lvlId" has invalid perSide value',
          );
        }

        exercises.add(ExerciseTargetDefinition.fromJson(e));
      }

      levels.add(
        LevelDefinition(
          id: lvlId,
          number: lvlNumber,
          sectionId: sectionId,
          title: (l['title'] ?? l['name'] ?? 'Level $lvlNumber').toString(),
          description: (l['description'] ?? l['focus'] ?? l['notes'] ?? '')
              .toString(),
          exercises: exercises,
        ),
      );
    }

    var expectedSectionStart = 1;
    for (final section in sections) {
      if (section.levelStart != expectedSectionStart) {
        throw LevelValidationException(
          'Sections must cover levels without gaps or overlap; expected level $expectedSectionStart, got ${section.levelStart}',
        );
      }
      expectedSectionStart = section.levelEnd + 1;
    }
    if (expectedSectionStart - 1 != levels.length) {
      throw LevelValidationException(
        'Section boundaries end at ${expectedSectionStart - 1}, but track contains ${levels.length} levels',
      );
    }

    int version = 1;
    if (decoded['version'] is int) {
      version = decoded['version'] as int;
    } else if (decoded['program_version'] != null) {
      final semver = decoded['program_version'].toString();
      final major = int.tryParse(semver.split('.').first);
      version = major ?? 1;
    } else if (decoded['schema_version'] is int) {
      version = decoded['schema_version'] as int;
    }

    return TrackDefinition(
      schemaVersion:
          decoded['schemaVersion'] as int? ??
          decoded['schema_version'] as int? ??
          1,
      trackId: trackId,
      trackName: trackName,
      category: category,
      version: version,
      sections: sections,
      levels: levels,
    );
  }

  static String _normalizeName(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[-_()]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  static void _validateLoad(
    String exerciseId,
    String levelId,
    Map<String, dynamic> exercise,
    Map<String, dynamic> target,
  ) {
    final load =
        target['load'] ??
        exercise['targetWeightKg'] ??
        exercise['target_weight_kg'] ??
        exercise['load'];
    if (load == null) return;
    if (load is num) {
      if (!load.isFinite || load < 0) {
        throw LevelValidationException(
          'Exercise "$exerciseId" in level "$levelId" has invalid weight',
        );
      }
      return;
    }
    if (load is! Map<String, dynamic>) {
      throw LevelValidationException(
        'Exercise "$exerciseId" in level "$levelId" has invalid load definition',
      );
    }
    final mode = load['mode'];
    if (mode == 'absolute_added_kg' || mode == 'absolute_kg') {
      final kg = load['kg'];
      if (kg is! num || !kg.isFinite || kg <= 0) {
        throw LevelValidationException(
          'Exercise "$exerciseId" in level "$levelId" requires a positive absolute load',
        );
      }
      return;
    }
    if (mode == 'unconfigured' ||
        mode == 'calibration_required' ||
        mode == 'bodyweight') {
      return;
    }
    if (mode == 'baseline_percentage') {
      final percent = load['percent'];
      final reference = load['reference'];
      if (percent is! num ||
          !percent.isFinite ||
          percent <= 0 ||
          reference is! String ||
          reference.trim().isEmpty) {
        throw LevelValidationException(
          'Exercise "$exerciseId" in level "$levelId" has an invalid baseline load',
        );
      }
      return;
    }
    throw LevelValidationException(
      'Exercise "$exerciseId" in level "$levelId" has unsupported load mode "$mode"',
    );
  }

  static void _validateAssistance(
    String exerciseId,
    String levelId,
    Map<String, dynamic> exercise,
    Map<String, dynamic> target,
  ) {
    final assistance =
        target['assistance'] ??
        exercise['targetAssistanceKg'] ??
        exercise['target_assistance_kg'] ??
        exercise['assistance'];
    if (assistance == null) return;
    if (assistance is num) {
      if (!assistance.isFinite || assistance < 0) {
        throw LevelValidationException(
          'Exercise "$exerciseId" in level "$levelId" has invalid assistance',
        );
      }
      return;
    }
    if (assistance is! Map<String, dynamic>) {
      throw LevelValidationException(
        'Exercise "$exerciseId" in level "$levelId" has invalid assistance definition',
      );
    }
    final mode = assistance['mode'];
    if (mode == 'at_most_baseline_assistance') {
      final reference = assistance['reference'];
      final reduction = assistance['reduce_kg_optional'];
      if (reference is! String ||
          reference.trim().isEmpty ||
          (reduction != null &&
              (reduction is! num || !reduction.isFinite || reduction < 0))) {
        throw LevelValidationException(
          'Exercise "$exerciseId" in level "$levelId" has invalid baseline assistance',
        );
      }
      return;
    }
    if (mode == 'variation') {
      final variation = assistance['variation'];
      if (variation is! String || variation.trim().isEmpty) {
        throw LevelValidationException(
          'Exercise "$exerciseId" in level "$levelId" has invalid assistance variation',
        );
      }
      return;
    }
    throw LevelValidationException(
      'Exercise "$exerciseId" in level "$levelId" has unsupported assistance mode "$mode"',
    );
  }
}
