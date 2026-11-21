import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import 'program_repository.dart';

final programRepositoryProvider = Provider<ProgramRepository>(
  (ref) => ProgramRepository(ref.watch(databaseProvider)),
);
final programProvider = StreamProvider<ProgramSnapshot>(
  (ref) => ref.watch(programRepositoryProvider).watchProgram(),
);
final exerciseLibraryProvider = StreamProvider<List<Exercise>>(
  (ref) => ref.watch(programRepositoryProvider).watchExercises(),
);
