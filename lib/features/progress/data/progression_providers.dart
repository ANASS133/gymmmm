import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../history/data/history_providers.dart';
import '../../history/data/training_archive.dart';
import 'progression_models.dart';

final pushUpMasteryProvider = Provider<ProgressionCategoryStatus>((ref) {
  final archive =
      ref.watch(trainingArchiveProvider).value ?? const TrainingArchive([]);
  return evaluateCategoryProgression(pushUpProgressionDef, archive);
});

final pullUpMasteryProvider = Provider<ProgressionCategoryStatus>((ref) {
  final archive =
      ref.watch(trainingArchiveProvider).value ?? const TrainingArchive([]);
  return evaluateCategoryProgression(pullUpProgressionDef, archive);
});
