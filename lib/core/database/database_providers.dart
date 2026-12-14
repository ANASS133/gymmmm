import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import '../../features/program/data/program_repository.dart';
import '../../features/challenges/data/challenge_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final databaseReadyProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(databaseProvider);
  var phase = 'opening storage';
  try {
    await db.initialize();
    phase = 'initializing defaults';
    await ProgramRepository(db).seedDefaults();
    phase = 'initializing challenge arena';
    await ChallengeRepository(db).initialize();
  } catch (error, stackTrace) {
    if (kDebugMode) {
      // Exception messages may contain SQL parameters and personal data.
      developer.log(
        'Failed while $phase (${error.runtimeType}). '
        'On Web, check sqlite3.wasm, drift_worker.dart.js, worker errors, '
        'and browser storage permissions.',
        name: 'FORGE.database',
        level: 1000,
        stackTrace: stackTrace,
      );
    }
    rethrow;
  }
});

final completedSessionsProvider = StreamProvider<List<WorkoutSession>>(
  (ref) => ref.watch(databaseProvider).watchCompletedSessions(),
);
