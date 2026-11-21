import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import 'workout_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => WorkoutRepository(ref.watch(databaseProvider)),
);
final activeSessionProvider = StreamProvider<WorkoutSession?>(
  (ref) => ref.watch(workoutRepositoryProvider).watchActive(),
);
final workoutSessionProvider = StreamProvider.family<WorkoutSnapshot?, int>(
  (ref, id) => ref.watch(workoutRepositoryProvider).watchSession(id),
);
