import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Represents a candidate alternative exercise for quick swapping during workouts.
class ExerciseSwapAlternative {
  const ExerciseSwapAlternative({
    required this.id,
    required this.name,
    required this.equipment,
    required this.category,
    required this.muscles,
    this.targetWeightKg,
    this.isPerHand = false,
    this.targetReps,
    this.targetHoldSeconds,
    this.isApproved = true,
  });

  final String id;
  final String name;
  final String equipment;
  final String category;
  final String muscles;
  final double? targetWeightKg;
  final bool isPerHand;
  final int? targetReps;
  final int? targetHoldSeconds;
  final bool isApproved;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'equipment': equipment,
    'category': category,
    'muscles': muscles,
    if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
    'isPerHand': isPerHand,
    if (targetReps != null) 'targetReps': targetReps,
    if (targetHoldSeconds != null) 'targetHoldSeconds': targetHoldSeconds,
    'isApproved': isApproved,
  };

  factory ExerciseSwapAlternative.fromJson(Map<String, dynamic> json) =>
      ExerciseSwapAlternative(
        id: json['id'] as String,
        name: json['name'] as String,
        equipment: json['equipment'] as String? ?? 'General',
        category: json['category'] as String? ?? 'Strength',
        muscles: json['muscles'] as String? ?? '',
        targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble(),
        isPerHand: json['isPerHand'] as bool? ?? false,
        targetReps: json['targetReps'] as int?,
        targetHoldSeconds: json['targetHoldSeconds'] as int?,
        isApproved: json['isApproved'] as bool? ?? false,
      );
}

/// Snapshotted target for a single set before substitution.
class OriginalSetTarget {
  const OriginalSetTarget({
    required this.position,
    this.targetReps,
    this.targetRepsMax,
    this.targetWeightKg,
    this.targetAssistanceKg,
    this.targetHoldSeconds,
  });

  final int position;
  final int? targetReps;
  final int? targetRepsMax;
  final double? targetWeightKg;
  final double? targetAssistanceKg;
  final int? targetHoldSeconds;

  Map<String, dynamic> toJson() => {
    'pos': position,
    if (targetReps != null) 'reps': targetReps,
    if (targetRepsMax != null) 'repsMax': targetRepsMax,
    if (targetWeightKg != null) 'wt': targetWeightKg,
    if (targetAssistanceKg != null) 'ast': targetAssistanceKg,
    if (targetHoldSeconds != null) 'hold': targetHoldSeconds,
  };

  factory OriginalSetTarget.fromJson(Map<String, dynamic> json) =>
      OriginalSetTarget(
        position: json['pos'] as int? ?? 0,
        targetReps: json['reps'] as int?,
        targetRepsMax: json['repsMax'] as int?,
        targetWeightKg: (json['wt'] as num?)?.toDouble(),
        targetAssistanceKg: (json['ast'] as num?)?.toDouble(),
        targetHoldSeconds: json['hold'] as int?,
      );
}

/// Metadata stored in `SessionExercises.notes` to track swap status and allow undo.
class ExerciseSwapInfo {
  const ExerciseSwapInfo({
    required this.originalMasteryId,
    required this.originalName,
    required this.originalEquipment,
    required this.originalCategory,
    required this.originalNotes,
    required this.currentAlternativeId,
    required this.currentAlternativeName,
    required this.isApproved,
    required this.originalSetTargets,
    this.originalActualMasteryId,
    this.hasIdentitySnapshot = false,
  });

  final String originalMasteryId;
  final String originalName;
  final String originalEquipment;
  final String originalCategory;
  final String originalNotes;
  final String currentAlternativeId;
  final String currentAlternativeName;
  final bool isApproved;
  final List<OriginalSetTarget> originalSetTargets;
  final String? originalActualMasteryId;
  final bool hasIdentitySnapshot;

  ExerciseSwapInfo copyWith({
    String? currentAlternativeId,
    String? currentAlternativeName,
    bool? isApproved,
  }) => ExerciseSwapInfo(
    originalMasteryId: originalMasteryId,
    originalName: originalName,
    originalEquipment: originalEquipment,
    originalCategory: originalCategory,
    originalNotes: originalNotes,
    currentAlternativeId: currentAlternativeId ?? this.currentAlternativeId,
    currentAlternativeName:
        currentAlternativeName ?? this.currentAlternativeName,
    isApproved: isApproved ?? this.isApproved,
    originalSetTargets: originalSetTargets,
    originalActualMasteryId: originalActualMasteryId,
    hasIdentitySnapshot: hasIdentitySnapshot,
  );

  static const _tagPrefix = '[SWAP_START]';
  static const _tagSuffix = '[SWAP_END]';

  String encodeTag() {
    final payload = {
      'v': 1,
      if (hasIdentitySnapshot)
        'originalActualMasteryId': originalActualMasteryId,
      'origId': originalMasteryId,
      'origName': originalName,
      'origEq': originalEquipment,
      'origCat': originalCategory,
      'origNotes': originalNotes,
      'altId': currentAlternativeId,
      'altName': currentAlternativeName,
      'approved': isApproved,
      'targets': originalSetTargets.map((t) => t.toJson()).toList(),
    };
    return '$_tagPrefix${jsonEncode(payload)}$_tagSuffix';
  }

  static String embedInNotes(String baseNotes, ExerciseSwapInfo swapInfo) {
    final clean = cleanNotes(baseNotes);
    final tag = swapInfo.encodeTag();
    return clean.isEmpty ? tag : '$tag $clean';
  }

  static ExerciseSwapInfo? tryParse(String? notes) {
    if (notes == null || notes.isEmpty) return null;
    final start = notes.indexOf(_tagPrefix);
    if (start < 0) return null;
    final end = notes.indexOf(_tagSuffix, start + _tagPrefix.length);
    if (end < 0) return null;

    final jsonStr = notes.substring(start + _tagPrefix.length, end);
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      final targetsList = (map['targets'] as List<dynamic>?) ?? const [];
      return ExerciseSwapInfo(
        originalActualMasteryId: map['originalActualMasteryId'] as String?,
        hasIdentitySnapshot: map.containsKey('originalActualMasteryId'),
        originalMasteryId: map['origId'] as String? ?? '',
        originalName: map['origName'] as String? ?? '',
        originalEquipment: map['origEq'] as String? ?? '',
        originalCategory: map['origCat'] as String? ?? '',
        originalNotes: map['origNotes'] as String? ?? '',
        currentAlternativeId: map['altId'] as String? ?? '',
        currentAlternativeName: map['altName'] as String? ?? '',
        isApproved: map['approved'] as bool? ?? false,
        originalSetTargets: [
          for (final t in targetsList)
            if (t is Map<String, dynamic>) OriginalSetTarget.fromJson(t),
        ],
      );
    } catch (_) {
      return null;
    }
  }

  static String cleanNotes(String notes) {
    final start = notes.indexOf(_tagPrefix);
    if (start < 0) return notes.trim();
    final end = notes.indexOf(_tagSuffix, start + _tagPrefix.length);
    if (end < 0) return notes.trim();
    final before = notes.substring(0, start).trim();
    final after = notes.substring(end + _tagSuffix.length).trim();
    return [before, after].where((s) => s.isNotEmpty).join(' ').trim();
  }
}

/// Catalog of curated exercise alternatives for active workout swapping.
class ExerciseSwapCatalog {
  static final Map<String, List<ExerciseSwapAlternative>> _catalog = {
    // -------------------------------------------------------------
    // GYM LEGS TRACK
    // -------------------------------------------------------------
    'hack_squat': const [
      ExerciseSwapAlternative(
        id: 'leg_press',
        name: 'Leg Press',
        equipment: 'Machine',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 40.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'goblet_squat',
        name: 'Goblet Squat',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes, Core',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
    ],
    'leg_press': const [
      ExerciseSwapAlternative(
        id: 'goblet_squat',
        name: 'Goblet Squat',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes, Core',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'barbell_back_squat',
        name: 'Barbell Back Squat',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes, Core',
        targetWeightKg: 20.0,
        isApproved: true,
      ),
    ],
    'barbell_back_squat': const [
      ExerciseSwapAlternative(
        id: 'leg_press',
        name: 'Leg Press',
        equipment: 'Machine',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 40.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'goblet_squat',
        name: 'Goblet Squat',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes, Core',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
    ],
    'goblet_squat': const [
      ExerciseSwapAlternative(
        id: 'leg_press',
        name: 'Leg Press',
        equipment: 'Machine',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 40.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'walking_lunge',
        name: 'Walking Lunges',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 5.0,
        isPerHand: true,
        isApproved: true,
      ),
    ],
    'seated_leg_curl': const [
      ExerciseSwapAlternative(
        id: 'leg_curl',
        name: 'Lying Leg Curl',
        equipment: 'Machine',
        category: 'Strength',
        muscles: 'Hamstrings',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'romanian_deadlift',
        name: 'Romanian Deadlift',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Hamstrings, Glutes',
        targetWeightKg: 20.0,
        isApproved: true,
      ),
    ],
    'leg_curl': const [
      ExerciseSwapAlternative(
        id: 'seated_leg_curl',
        name: 'Seated Leg Curl',
        equipment: 'Machine',
        category: 'Strength',
        muscles: 'Hamstrings',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'romanian_deadlift',
        name: 'Romanian Deadlift',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Hamstrings, Glutes',
        targetWeightKg: 20.0,
        isApproved: true,
      ),
    ],
    'romanian_deadlift': const [
      ExerciseSwapAlternative(
        id: 'single_leg_rdl',
        name: 'Single-leg RDL',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Hamstrings, Glutes, Balance',
        targetWeightKg: 5.0,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'leg_curl',
        name: 'Leg Curl',
        equipment: 'Machine',
        category: 'Strength',
        muscles: 'Hamstrings',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
    ],
    'bulgarian_split_squat': const [
      ExerciseSwapAlternative(
        id: 'walking_lunge',
        name: 'Walking Lunges',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 5.0,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'goblet_squat',
        name: 'Goblet Squat',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
    ],
    'walking_lunge': const [
      ExerciseSwapAlternative(
        id: 'bulgarian_split_squat',
        name: 'Bulgarian Split Squat',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 5.0,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'goblet_squat',
        name: 'Goblet Squat',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Quadriceps, Glutes',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
    ],
    'calf_raise': const [
      ExerciseSwapAlternative(
        id: 'standing_dumbbell_calf_raise',
        name: 'Standing Dumbbell Calf Raises',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Calves',
        targetWeightKg: 5.0,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'single_leg_calf_raise',
        name: 'Bodyweight Single-leg Calf Raises',
        equipment: 'Bodyweight',
        category: 'Strength',
        muscles: 'Calves',
        isApproved: true,
      ),
    ],

    // -------------------------------------------------------------
    // GYM PULL TRACK
    // -------------------------------------------------------------
    'lat_pulldown': const [
      ExerciseSwapAlternative(
        id: 'strict_pullup',
        name: 'Strict Pull-ups',
        equipment: 'Pull-up bar',
        category: 'Calisthenics',
        muscles: 'Lats, Upper Back, Biceps',
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'seated_cable_row',
        name: 'Seated Cable Row',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Lats, Upper Back, Biceps',
        targetWeightKg: 40.0,
        isApproved: false,
      ),
    ],
    'seated_cable_row': const [
      ExerciseSwapAlternative(
        id: 'chest_supported_row',
        name: 'Dumbbell Chest-supported Row',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Upper Back, Rhomboids, Lats',
        targetWeightKg: 7.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'one_arm_dumbbell_row',
        name: 'One-arm Dumbbell Row',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Lats, Upper Back, Core',
        targetWeightKg: 20.0,
        isPerHand: true,
        isApproved: true,
      ),
    ],
    'chest_supported_row': const [
      ExerciseSwapAlternative(
        id: 'seated_cable_row',
        name: 'Seated Cable Row',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Upper Back, Lats, Biceps',
        targetWeightKg: 40.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'one_arm_dumbbell_row',
        name: 'One-arm Dumbbell Row',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Lats, Upper Back, Core',
        targetWeightKg: 20.0,
        isPerHand: true,
        isApproved: true,
      ),
    ],
    'one_arm_dumbbell_row': const [
      ExerciseSwapAlternative(
        id: 'chest_supported_row',
        name: 'Dumbbell Chest-supported Row',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Upper Back, Lats',
        targetWeightKg: 7.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'seated_cable_row',
        name: 'Seated Cable Row',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Lats, Upper Back, Biceps',
        targetWeightKg: 40.0,
        isApproved: true,
      ),
    ],
    'barbell_row': const [
      ExerciseSwapAlternative(
        id: 'chest_supported_row',
        name: 'Dumbbell Chest-supported Row',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Upper Back, Lats',
        targetWeightKg: 7.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'seated_cable_row',
        name: 'Seated Cable Row',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Upper Back, Lats',
        targetWeightKg: 40.0,
        isApproved: true,
      ),
    ],
    'face_pull': const [
      ExerciseSwapAlternative(
        id: 'dumbbell_rear_delt_fly',
        name: 'Dumbbell Rear Delt Fly',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Rear Deltoids, Rotator Cuff',
        targetWeightKg: 2.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'seated_cable_row',
        name: 'Seated Cable Row (High Elbows)',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Upper Back, Rear Delts',
        targetWeightKg: 40.0,
        isApproved: false,
      ),
    ],
    'dumbbell_rear_delt_fly': const [
      ExerciseSwapAlternative(
        id: 'face_pull',
        name: 'Face Pull',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Rear Deltoids, Rotator Cuff',
        targetWeightKg: 10.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'seated_cable_row',
        name: 'Seated Cable Row',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Upper Back, Lats',
        targetWeightKg: 40.0,
        isApproved: false,
      ),
    ],
    'biceps_curl': const [
      ExerciseSwapAlternative(
        id: 'hammer_curl',
        name: 'Dumbbell Hammer Curl',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Biceps, Brachialis, Forearms',
        targetWeightKg: 7.5,
        isPerHand: true,
        isApproved: true,
      ),
    ],
    'hammer_curl': const [
      ExerciseSwapAlternative(
        id: 'biceps_curl',
        name: 'Dumbbell Biceps Curl',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Biceps, Forearms',
        targetWeightKg: 7.5,
        isPerHand: true,
        isApproved: true,
      ),
    ],

    // -------------------------------------------------------------
    // GYM PUSH TRACK
    // -------------------------------------------------------------
    'barbell_bench_press': const [
      ExerciseSwapAlternative(
        id: 'dumbbell_bench_press',
        name: 'Dumbbell Bench Press',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Chest, Anterior Deltoids, Triceps',
        targetWeightKg: 12.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'incline_barbell_press',
        name: 'Incline Barbell Press',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Upper Chest, Triceps',
        targetWeightKg: 25.0,
        isApproved: true,
      ),
    ],
    'dumbbell_bench_press': const [
      ExerciseSwapAlternative(
        id: 'incline_dumbbell_press',
        name: 'Incline Dumbbell Press',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Upper Chest, Anterior Deltoids',
        targetWeightKg: 12.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'barbell_bench_press',
        name: 'Barbell Bench Press',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Chest, Triceps',
        targetWeightKg: 25.0,
        isApproved: true,
      ),
    ],
    'incline_dumbbell_press': const [
      ExerciseSwapAlternative(
        id: 'dumbbell_bench_press',
        name: 'Dumbbell Bench Press',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Chest, Anterior Deltoids, Triceps',
        targetWeightKg: 12.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'incline_barbell_press',
        name: 'Incline Barbell Press',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Upper Chest, Triceps',
        targetWeightKg: 25.0,
        isApproved: true,
      ),
    ],
    'incline_barbell_press': const [
      ExerciseSwapAlternative(
        id: 'incline_dumbbell_press',
        name: 'Incline Dumbbell Press',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Upper Chest, Anterior Deltoids',
        targetWeightKg: 12.5,
        isPerHand: true,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'barbell_bench_press',
        name: 'Barbell Bench Press',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Chest, Triceps',
        targetWeightKg: 25.0,
        isApproved: true,
      ),
    ],
    'shoulder_press': const [
      ExerciseSwapAlternative(
        id: 'overhead_press',
        name: 'Standing Overhead Press',
        equipment: 'Barbell',
        category: 'Strength',
        muscles: 'Shoulders, Upper Chest, Triceps',
        targetWeightKg: 20.0,
        isApproved: true,
      ),
    ],
    'overhead_press': const [
      ExerciseSwapAlternative(
        id: 'shoulder_press',
        name: 'Dumbbell Shoulder Press',
        equipment: 'Dumbbells',
        category: 'Strength',
        muscles: 'Shoulders, Triceps',
        targetWeightKg: 10.0,
        isPerHand: true,
        isApproved: true,
      ),
    ],
    'triceps_pushdown': const [
      ExerciseSwapAlternative(
        id: 'overhead_triceps_extension',
        name: 'Overhead Cable Triceps Extension',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Triceps (Long Head)',
        targetWeightKg: 12.5,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'close_pushup',
        name: 'Close-grip Push-ups',
        equipment: 'Bodyweight',
        category: 'Calisthenics',
        muscles: 'Triceps, Chest',
        isApproved: true,
      ),
    ],
    'overhead_triceps_extension': const [
      ExerciseSwapAlternative(
        id: 'triceps_pushdown',
        name: 'Triceps Pushdown',
        equipment: 'Cable',
        category: 'Strength',
        muscles: 'Triceps (Lateral Head)',
        targetWeightKg: 15.0,
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'close_pushup',
        name: 'Close-grip Push-ups',
        equipment: 'Bodyweight',
        category: 'Calisthenics',
        muscles: 'Triceps, Chest',
        isApproved: true,
      ),
    ],

    // -------------------------------------------------------------
    // HOME PUSHUPS & PULLUPS TRACKS
    // -------------------------------------------------------------
    'standard_pushup': const [
      ExerciseSwapAlternative(
        id: 'close_pushup',
        name: 'Close-grip Push-ups',
        equipment: 'Bodyweight',
        category: 'Calisthenics',
        muscles: 'Triceps, Chest',
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'wide_pushup',
        name: 'Wide Push-ups',
        equipment: 'Bodyweight',
        category: 'Calisthenics',
        muscles: 'Chest, Shoulders',
        isApproved: true,
      ),
    ],
    'close_pushup': const [
      ExerciseSwapAlternative(
        id: 'diamond_pushup',
        name: 'Diamond Push-ups',
        equipment: 'Bodyweight',
        category: 'Calisthenics',
        muscles: 'Triceps, Chest',
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'standard_pushup',
        name: 'Standard Push-ups',
        equipment: 'Bodyweight',
        category: 'Calisthenics',
        muscles: 'Chest, Triceps',
        isApproved: true,
      ),
    ],
    'strict_pullup': const [
      ExerciseSwapAlternative(
        id: 'chinup',
        name: 'Strict Chin-ups',
        equipment: 'Pull-up bar',
        category: 'Calisthenics',
        muscles: 'Lats, Biceps',
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'neutral_pullup',
        name: 'Neutral-grip Pull-ups',
        equipment: 'Pull-up bar',
        category: 'Calisthenics',
        muscles: 'Lats, Brachialis',
        isApproved: true,
      ),
    ],
    'chinup': const [
      ExerciseSwapAlternative(
        id: 'strict_pullup',
        name: 'Strict Pull-ups',
        equipment: 'Pull-up bar',
        category: 'Calisthenics',
        muscles: 'Lats, Biceps',
        isApproved: true,
      ),
      ExerciseSwapAlternative(
        id: 'neutral_pullup',
        name: 'Neutral-grip Pull-ups',
        equipment: 'Pull-up bar',
        category: 'Calisthenics',
        muscles: 'Lats, Brachialis',
        isApproved: true,
      ),
    ],
  };

  /// Normalizes an exercise ID or name to look up in the catalog.
  static String normalizeKey(String idOrName) {
    return idOrName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Returns 2–3 recommended alternatives for the given exercise ID or name,
  /// sorting any user-preferred alternative first.
  static List<ExerciseSwapAlternative> getAlternatives(
    String exerciseIdOrName, {
    String? preferredAlternativeId,
  }) {
    final key = normalizeKey(exerciseIdOrName);
    var list = _catalog[key];

    // Fallback: try matching keys by containment
    if (list == null || list.isEmpty) {
      for (final entry in _catalog.entries) {
        if (key.contains(entry.key) || entry.key.contains(key)) {
          list = entry.value;
          break;
        }
      }
    }

    if (list == null || list.isEmpty) {
      return const [];
    }

    final result = List<ExerciseSwapAlternative>.from(list);
    if (preferredAlternativeId != null &&
        preferredAlternativeId.trim().isNotEmpty) {
      final prefNorm = normalizeKey(preferredAlternativeId);
      final prefIdx = result.indexWhere(
        (a) =>
            normalizeKey(a.id) == prefNorm || normalizeKey(a.name) == prefNorm,
      );
      if (prefIdx > 0) {
        final prefItem = result.removeAt(prefIdx);
        result.insert(0, prefItem);
      }
    }
    return result;
  }

  /// Checks if a substitution from [originalIdOrName] to [targetIdOrName] is catalog-approved.
  static bool isApprovedSubstitution(
    String originalIdOrName,
    String targetIdOrName,
  ) {
    final alternatives = getAlternatives(originalIdOrName);
    final targetNorm = normalizeKey(targetIdOrName);
    return alternatives.any(
      (a) =>
          a.isApproved &&
          (normalizeKey(a.id) == targetNorm ||
              normalizeKey(a.name) == targetNorm),
    );
  }
}

/// Service to persist and retrieve user swap preferences across sessions.
class ExerciseSwapPreferencesService {
  ExerciseSwapPreferencesService._();
  static final ExerciseSwapPreferencesService instance =
      ExerciseSwapPreferencesService._();

  static const _settingsKey = 'exercise_swap_preferences';
  final Map<String, String> _cache = {};
  bool _loaded = false;

  void invalidateCache() {
    _cache.clear();
    _loaded = false;
  }

  Future<void> _load(AppDatabase db) async {
    if (_loaded) return;
    try {
      final row = await (db.select(
        db.appSettings,
      )..where((s) => s.key.equals(_settingsKey))).getSingleOrNull();
      if (row != null && row.value.isNotEmpty) {
        final map = jsonDecode(row.value) as Map<String, dynamic>;
        _cache.clear();
        for (final e in map.entries) {
          if (e.value is String) {
            _cache[e.key] = e.value as String;
          }
        }
      }
      _loaded = true;
    } catch (_) {
      _loaded = true;
    }
  }

  Future<void> _save(AppDatabase db) async {
    try {
      await db
          .into(db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: _settingsKey,
              value: jsonEncode(_cache),
            ),
          );
    } catch (_) {}
  }

  Future<String?> getPreferredAlternative(
    AppDatabase db,
    String originalIdOrName,
  ) async {
    await _load(db);
    final key = ExerciseSwapCatalog.normalizeKey(originalIdOrName);
    return _cache[key];
  }

  String? getPreferredAlternativeSync(String originalIdOrName) {
    final key = ExerciseSwapCatalog.normalizeKey(originalIdOrName);
    return _cache[key];
  }

  Future<void> setPreferredAlternative(
    AppDatabase db,
    String originalIdOrName,
    String alternativeId,
  ) async {
    await _load(db);
    final key = ExerciseSwapCatalog.normalizeKey(originalIdOrName);
    _cache[key] = alternativeId;
    await _save(db);
  }

  Future<void> clearPreferredAlternative(
    AppDatabase db,
    String originalIdOrName,
  ) async {
    await _load(db);
    final key = ExerciseSwapCatalog.normalizeKey(originalIdOrName);
    _cache.remove(key);
    await _save(db);
  }
}
