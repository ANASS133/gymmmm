import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import 'challenge_repository.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>(
  (ref) => ChallengeRepository(ref.watch(databaseProvider)),
);

final challengeArenaProvider = StreamProvider<ArenaSnapshot>((ref) async* {
  await ref.watch(databaseReadyProvider.future);
  final repository = ref.watch(challengeRepositoryProvider);
  await repository.refresh();
  yield* repository.watch();
});
