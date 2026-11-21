import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import 'history_repository.dart';
import 'training_archive.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepository(ref.watch(databaseProvider)),
);
final trainingArchiveProvider = StreamProvider<TrainingArchive>(
  (ref) => ref.watch(historyRepositoryProvider).watchArchive(),
);
