import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import 'baseline_repository.dart';
import 'level_loader.dart';
import 'level_repository.dart';

final levelRepositoryProvider = Provider<LevelRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return LevelRepository(db);
});

final baselineRepositoryProvider = Provider<BaselineRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return BaselineRepository(db);
});

final exerciseBaselinesStreamProvider = StreamProvider<List<ExerciseBaseline>>((
  ref,
) {
  final repo = ref.watch(baselineRepositoryProvider);
  return repo.watchAll();
});

final exerciseBaselineMapProvider = Provider<Map<String, ExerciseBaseline>>((
  ref,
) {
  final list = ref.watch(exerciseBaselinesStreamProvider).value ?? const [];
  return {for (final b in list) b.exerciseId: b};
});

final trackLoaderProvider = FutureProvider.family<TrackLoadResult, String>((
  ref,
  trackId,
) async {
  final result = await LevelAssetLoader.loadTrack(trackId);
  if (result is TrackLoaded) {
    final repo = ref.read(levelRepositoryProvider);
    await repo.syncTrack(result.track);
  }
  return result;
});

final trackProgressStreamProvider =
    StreamProvider.family<List<LevelProgressRecord>, String>((ref, trackId) {
      final repo = ref.watch(levelRepositoryProvider);
      return repo.watchTrackProgress(trackId);
    });

final trackAttemptsStreamProvider =
    StreamProvider.family<List<LevelAttempt>, String>((ref, trackId) {
      final repo = ref.watch(levelRepositoryProvider);
      return repo.watchTrackAttempts(trackId);
    });
