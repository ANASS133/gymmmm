import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../history/data/history_providers.dart';
import '../../history/data/training_archive.dart';
import 'exercise_analytics.dart';

typedef AnalyticsRequest = ({String key, ProgressRange range, DateTime day});
final exerciseAnalyticsProvider =
    Provider.family<ExerciseAnalytics, AnalyticsRequest>(
      (ref, request) => calculateAnalytics(
        ref.watch(trainingArchiveProvider).asData?.value ??
            const TrainingArchive([]),
        request.key,
        request.range,
        request.day,
      ),
    );

final periodVolumeProvider =
    Provider.family<double?, ({ProgressRange range, DateTime day})>(
      (ref, request) => totalTrainingVolume(
        ref.watch(trainingArchiveProvider).asData?.value ??
            const TrainingArchive([]),
        request.range,
        request.day,
      ),
    );
