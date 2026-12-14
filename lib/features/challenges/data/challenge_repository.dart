import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';
import '../../../core/exercises/performance_validity.dart';
import '../../workout/data/workout_exercise_rules.dart';
import 'challenge_catalog.dart';

class ChallengeRecord {
  ChallengeRecord(this.data);
  final Map<String, dynamic> data;
  String get challengeId => data['challengeId'] as String;
  String get exerciseId => data['exerciseId'] as String;
  int get value => data['value'] as int;
  int get version => data['version'] as int;
  DateTime get date => DateTime.parse(data['date'] as String).toLocal();
  int? get sessionId => data['sessionId'] as int?;
  int? get setId => data['setId'] as int?;
  int? get setNumber => data['setNumber'] as int?;
  String get source => data['source'] as String;
  String? get sourceId => data['sourceId'] as String?;
  int? get tier => data['tier'] as int?;
  int? get threshold => data['threshold'] as int?;
  bool get isValid => data['valid'] != false;
  bool sameSource(ChallengeRecord other) =>
      challengeId == other.challengeId &&
      (sessionId == null
          ? sourceId == other.sourceId
          : sessionId == other.sessionId && setId == other.setId);
}

class ArenaSnapshot {
  ArenaSnapshot(this.attempts, this.medals);
  // Invalidated imported evidence remains inspectable but never contributes to PBs.
  final List<ChallengeRecord> attempts, medals;
  List<ChallengeRecord> historyFor(String id) =>
      attempts.where((a) => a.challengeId == id).toList();
  List<ChallengeRecord> attemptsFor(String id) =>
      historyFor(id).where((a) => a.isValid).toList();
  List<ChallengeRecord> medalsFor(String id) =>
      medals.where((a) => a.challengeId == id).toList()
        ..sort((a, b) => a.tier!.compareTo(b.tier!));
  int? bestFor(String id) {
    final values = attemptsFor(id).map((a) => a.value);
    return values.isEmpty ? null : values.reduce((a, b) => a > b ? a : b);
  }

  bool currentlyQualifies(ChallengeDefinition c, int tier) =>
      (bestFor(c.id) ?? -1) >= c.targets[tier];
  ChallengeRecord? evidenceFor(ChallengeRecord medal) {
    final qualifying = attemptsFor(medal.challengeId)
        .where((a) => a.value >= medal.threshold!);
    return qualifying.where((a) => a.sameSource(medal)).firstOrNull ??
        qualifying.firstOrNull;
  }

  ChallengeRecord? currentSource(ChallengeRecord medal) =>
      historyFor(medal.challengeId)
          .where((a) => a.sameSource(medal))
          .firstOrNull;
  int get verifiedMedals => medals.where((m) => evidenceFor(m) != null).length;
  int get completed =>
      challengeCatalog.where((c) => currentlyQualifies(c, 2)).length;
}

/// Derived attempts and immutable historical awards use separate SQLite keys.
/// Existing backups already include app_settings; no schema rewrite is required.
class ChallengeRepository {
  ChallengeRepository(this.db);
  final AppDatabase db;
  static const _prefix = 'challenge_arena/';

  Future<void> _put(String key, Map<String, dynamic> data) async {
    final encoded = jsonEncode(data);
    final current = await (db.select(
      db.appSettings,
    )..where((s) => s.key.equals('$_prefix$key'))).getSingleOrNull();
    if (current?.value == encoded) return;
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: '$_prefix$key', value: encoded),
        );
  }

  Future<bool> _exists(String key) async =>
      await (db.select(
        db.appSettings,
      )..where((s) => s.key.equals('$_prefix$key'))).getSingleOrNull() !=
      null;

  Future<void> initialize() async {
    await db.transaction(() async {
      final exercises = await db.select(db.exercises).get();
      for (final c in challengeCatalog) {
        // Only explicit canonical aliases qualify; generic legacy L-sit remains separate.
        if (!exercises.any(
          (e) => ExerciseIdentity.forName(e.name) == c.exerciseId,
        )) {
          await db
              .into(db.exercises)
              .insert(
                ExercisesCompanion.insert(
                  name: c.name,
                  category: const Value('Calisthenics'),
                  equipment: Value(c.equipment),
                  muscleGroups: Value(c.muscles),
                  instructions: Value(c.technique),
                ),
              );
        }
      }
    });
    await refresh();
  }

  Future<String?> libraryIdentity(int? id) async {
    if (id == null) return null;
    final exercise = await (db.select(
      db.exercises,
    )..where((e) => e.id.equals(id))).getSingleOrNull();
    return exercise == null ? null : ExerciseIdentity.forName(exercise.name);
  }

  /// Reconcile derived evidence against current completed source sets, including
  /// zero, corrections, invalidations and deletions. Original medal snapshots
  /// are never overwritten. Legacy source keys are coalesced on first refresh.
  Future<void> refresh({int? sessionId}) => db.transaction(() async {
    final stored = await (db.select(
      db.appSettings,
    )..where((s) => s.key.like('${_prefix}attempt/%'))).get();
    final imported = <String, List<AppSetting>>{};
    for (final row in stored) {
      final data = jsonDecode(row.value) as Map<String, dynamic>;
      final sid = data['sessionId'] as int?;
      if (sid == null || (sessionId != null && sid != sessionId)) continue;
      final token = '$sid/${data['setId']}/${data['exerciseId']}';
      imported.putIfAbsent(token, () => []).add(row);
    }
    final query = db.select(db.sessionSets).join([
      innerJoin(
        db.sessionExercises,
        db.sessionExercises.id.equalsExp(db.sessionSets.sessionExerciseId),
      ),
      innerJoin(
        db.workoutSessions,
        db.workoutSessions.id.equalsExp(db.sessionExercises.sessionId),
      ),
    ])..where(db.workoutSessions.completedAt.isNotNull());
    if (sessionId != null) query.where(db.workoutSessions.id.equals(sessionId));
    query.where(
      const CustomExpression<bool>(
        'NOT EXISTS (SELECT 1 FROM level_attempts a '
        'WHERE a.session_id = workout_sessions.id AND a.is_abandoned = 1)',
      ),
    );
    query.orderBy([
      OrderingTerm.asc(db.workoutSessions.completedAt),
      OrderingTerm.asc(db.sessionSets.id),
    ]);
    final seen = <String>{};
    for (final row in await query.get()) {
      final ex = row.readTable(db.sessionExercises);
      final set = row.readTable(db.sessionSets);
      final session = row.readTable(db.workoutSessions);
      final identity = ExerciseIdentity.canonicalId(ex);
      final c = challengeCatalog
          .where((c) => c.exerciseId == identity)
          .firstOrNull;
      if (c == null ||
          !isValidRecordedSet(ex, set) ||
          ExerciseIdentity.convention(ex) != 'bodyweight' ||
          usesAssistance(ex, set) ||
          (set.assistanceKg ?? 0) > 0 ||
          ex.name.toLowerCase().contains('assisted'))
        continue;
      final value = c.isHold ? set.holdSeconds : set.reps;
      if (value == null || value < 0) continue;
      final token = '${session.id}/${set.id}/$identity';
      seen.add(token);
      final existing = imported[token] ?? [];
      final previous = existing.isEmpty
          ? null
          : jsonDecode(existing.first.value) as Map<String, dynamic>;
      final sourceId = 'workout/${session.id}/${ex.id}/${set.id}/$identity';
      final key = 'attempt/$sourceId';
      final data = <String, dynamic>{
        ...?previous,
        'challengeId': c.id,
        'exerciseId': identity,
        'version': previous?['version'] ?? c.version,
        'targets': previous?['targets'] ?? c.targets,
        'unit': previous?['unit'] ?? c.unit,
        'value': value,
        'date': session.completedAt!.toUtc().toIso8601String(),
        'source': session.name,
        'sourceId': sourceId,
        'sessionId': session.id,
        'sessionExerciseId': ex.id,
        'setId': set.id,
        'setNumber': set.position + 1,
        'valid': true,
        'invalidationReason': null,
      };
      await _put(key, data);
      // Remove redundant derived copies, never historical medal awards.
      for (final old in existing) {
        if (old.key != '$_prefix$key') {
          await (db.delete(
            db.appSettings,
          )..where((s) => s.key.equals(old.key))).go();
        }
      }
      await _award(c, data);
    }
    for (final entry in imported.entries) {
      if (seen.contains(entry.key)) continue;
      // Retain one invalidated record for inspection; it cannot remain a PB.
      final first = entry.value.first;
      final data = jsonDecode(first.value) as Map<String, dynamic>;
      await _put(first.key.substring(_prefix.length), {
        ...data,
        'valid': false,
        'invalidationReason':
            'Source removed or no longer a valid completed set.',
      });
      for (final duplicate in entry.value.skip(1)) {
        await (db.delete(
          db.appSettings,
        )..where((s) => s.key.equals(duplicate.key))).go();
      }
    }
  });

  Future<List<String>> submit(
    ChallengeDefinition c,
    int value, {
    required bool techniqueConfirmed,
  }) => db.transaction(() async {
    if (!techniqueConfirmed || value < 0 || !challengeCatalog.contains(c)) {
      throw ArgumentError(
        'Enter actual performance and confirm clean technique.',
      );
    }
    final now = DateTime.now();
    var sequence = now.microsecondsSinceEpoch;
    while (await _exists('attempt/standalone/$sequence')) {
      sequence++;
    }
    final sourceId = 'standalone/$sequence';
    final data = <String, dynamic>{
      'challengeId': c.id,
      'exerciseId': c.exerciseId,
      'version': c.version,
      'value': value,
      'date': now.toUtc().toIso8601String(),
      'source': 'Standalone challenge',
      'sourceId': sourceId,
      'sessionId': null,
      'setId': null,
      'targets': c.targets,
      'unit': c.unit,
      'valid': true,
    };
    await _put('attempt/$sourceId', data);
    return _award(c, data);
  });

  Future<List<String>> _award(
    ChallengeDefinition c,
    Map<String, dynamic> data,
  ) async {
    final targets = (data['targets'] as List).cast<int>();
    final earned = <String>[];
    for (var tier = 0; tier < targets.length; tier++) {
      final key = 'medal/${c.id}/$tier';
      if ((data['value'] as int) >= targets[tier] && !await _exists(key)) {
        await _put(key, {...data, 'tier': tier, 'threshold': targets[tier]});
        earned.add(medalNames[tier]);
      }
    }
    return earned;
  }

  Stream<ArenaSnapshot> watch() =>
      (db.select(
        db.appSettings,
      )..where((s) => s.key.like('$_prefix%'))).watch().map((rows) {
        final attempts = <ChallengeRecord>[], medals = <ChallengeRecord>[];
        for (final row in rows) {
          if (!row.key.startsWith('${_prefix}attempt/') &&
              !row.key.startsWith('${_prefix}medal/'))
            continue;
          final record = ChallengeRecord(
            jsonDecode(row.value) as Map<String, dynamic>,
          );
          (row.key.startsWith('${_prefix}attempt/') ? attempts : medals).add(
            record,
          );
        }
        attempts.sort((a, b) => b.date.compareTo(a.date));
        return ArenaSnapshot(attempts, medals);
      });
}
