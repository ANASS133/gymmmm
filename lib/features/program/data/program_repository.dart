import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'default_program.dart';

class ProgramSnapshot {
  const ProgramSnapshot({
    required this.templates,
    required this.days,
    required this.entries,
    required this.sets,
    required this.exercises,
  });
  final List<WorkoutTemplate> templates;
  final List<ScheduleDay> days;
  final List<TemplateExercise> entries;
  final List<TemplateSet> sets;
  final List<Exercise> exercises;

  List<TemplateExercise> entriesFor(int id) =>
      entries.where((e) => e.templateId == id).toList()
        ..sort((a, b) => a.position.compareTo(b.position));
  List<TemplateSet> setsFor(int id) =>
      sets.where((s) => s.templateExerciseId == id).toList()
        ..sort((a, b) => a.position.compareTo(b.position));
  Exercise exerciseFor(int id) => exercises.firstWhere((e) => e.id == id);
  WorkoutTemplate? templateForDay(int weekday) {
    final id = days.where((d) => d.weekday == weekday).firstOrNull?.templateId;
    return templates.where((t) => t.id == id).firstOrNull;
  }
}

class ProgramRepository {
  ProgramRepository(this.db);
  final AppDatabase db;

  Future<void> seedDefaults() => db.transaction(() async {
    const seedKey = 'program_seed_v1';
    const seedV2Key = 'program_seed_v2';
    final hasV1 =
        await (db.select(
          db.appSettings,
        )..where((s) => s.key.equals(seedKey))).getSingleOrNull() !=
        null;
    final hasV2 =
        await (db.select(
          db.appSettings,
        )..where((s) => s.key.equals(seedV2Key))).getSingleOrNull() !=
        null;

    if (hasV1 && hasV2) {
      return;
    }

    if (hasV1 && !hasV2) {
      // Existing database: only replace if still on the unmodified legacy default schedule.
      final isUnmodifiedLegacy = await _isUnmodifiedLegacyDefault();
      if (isUnmodifiedLegacy) {
        await applyForgeDefaultSchedule();
      } else {
        await _ensureDefaultExercises();
        await db
            .into(db.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion.insert(key: seedV2Key, value: '1'),
            );
      }
      return;
    }

    final exerciseIds = await _ensureDefaultExercises();
    final dayTemplates = <int, int>{};
    var position = (await db.select(db.workoutTemplates).get()).fold(
      0,
      (n, t) => t.position >= n ? t.position + 1 : n,
    );
    for (final plan in defaultProgram) {
      final existing = await (db.select(
        db.workoutTemplates,
      )..where((t) => t.name.equals(plan.name))).get();
      if (existing.isNotEmpty) {
        dayTemplates[plan.day] = existing.first.id;
        continue;
      }
      final id = await db
          .into(db.workoutTemplates)
          .insert(
            WorkoutTemplatesCompanion.insert(
              name: plan.name,
              position: Value(position++),
              notes: Value(plan.notes),
            ),
          );
      dayTemplates[plan.day] = id;
      for (var i = 0; i < plan.exercises.length; i++) {
        final prescription = plan.exercises[i];
        final entryId = await db
            .into(db.templateExercises)
            .insert(
              TemplateExercisesCompanion.insert(
                templateId: id,
                exerciseId: exerciseIds[prescription.name]!,
                position: i,
              ),
            );
        for (var j = 0; j < prescription.sets; j++) {
          await db
              .into(db.templateSets)
              .insert(
                TemplateSetsCompanion.insert(
                  templateExerciseId: entryId,
                  position: j,
                  reps: Value(prescription.min),
                  repsMax: Value(prescription.max),
                  holdSeconds: Value(prescription.hold),
                ),
              );
        }
      }
    }
    for (var day = 1; day <= 7; day++) {
      await db
          .into(db.scheduleDays)
          .insert(
            ScheduleDaysCompanion.insert(
              weekday: Value(day),
              templateId: Value(dayTemplates[day]),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: seedKey, value: '1'),
        );
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: seedV2Key, value: '1'),
        );
  });

  /// Explicitly applies the FORGE 7-day weekly mastery + core schedule.
  /// Preserves all workout history, custom exercises, and mastery progress.
  Future<void> applyForgeDefaultSchedule() => db.transaction(() async {
    final exerciseIds = await _ensureDefaultExercises();

    // Remove only unmodified legacy default templates if present.
    final existingTemplates = await db.select(db.workoutTemplates).get();
    for (final t in existingTemplates) {
      if (legacyDefaultTemplateNames.contains(t.name)) {
        await (db.delete(
          db.workoutTemplates,
        )..where((row) => row.id.equals(t.id))).go();
      }
    }

    var position = (await db.select(db.workoutTemplates).get()).fold(
      0,
      (n, t) => t.position >= n ? t.position + 1 : n,
    );
    final dayTemplates = <int, int>{};

    for (final plan in defaultProgram) {
      final existing = await (db.select(
        db.workoutTemplates,
      )..where((t) => t.name.equals(plan.name))).get();
      if (existing.isNotEmpty) {
        dayTemplates[plan.day] = existing.first.id;
        continue;
      }
      final id = await db
          .into(db.workoutTemplates)
          .insert(
            WorkoutTemplatesCompanion.insert(
              name: plan.name,
              position: Value(position++),
              notes: Value(plan.notes),
            ),
          );
      dayTemplates[plan.day] = id;
      for (var i = 0; i < plan.exercises.length; i++) {
        final prescription = plan.exercises[i];
        final entryId = await db
            .into(db.templateExercises)
            .insert(
              TemplateExercisesCompanion.insert(
                templateId: id,
                exerciseId: exerciseIds[prescription.name]!,
                position: i,
              ),
            );
        for (var j = 0; j < prescription.sets; j++) {
          await db
              .into(db.templateSets)
              .insert(
                TemplateSetsCompanion.insert(
                  templateExerciseId: entryId,
                  position: j,
                  reps: Value(prescription.min),
                  repsMax: Value(prescription.max),
                  holdSeconds: Value(prescription.hold),
                ),
              );
        }
      }
    }

    for (var day = 1; day <= 7; day++) {
      await db
          .into(db.scheduleDays)
          .insertOnConflictUpdate(
            ScheduleDaysCompanion.insert(
              weekday: Value(day),
              templateId: Value(dayTemplates[day]),
            ),
          );
    }

    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: 'program_seed_v1', value: '1'),
        );
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: 'program_seed_v2', value: '1'),
        );
  });

  Future<Map<String, int>> _ensureDefaultExercises() async {
    final exerciseIds = <String, int>{};
    for (final seed in defaultExercises) {
      final existing = await (db.select(
        db.exercises,
      )..where((e) => e.name.lower().equals(seed.name.toLowerCase()))).get();
      exerciseIds[seed.name] =
          existing.firstOrNull?.id ??
          await db
              .into(db.exercises)
              .insert(
                ExercisesCompanion.insert(
                  name: seed.name,
                  muscleGroups: Value(seed.muscles),
                  category: Value(seed.type),
                  equipment: Value(seed.equipment),
                  instructions: Value(seed.instructions),
                ),
              );
    }
    return exerciseIds;
  }

  Future<bool> _isUnmodifiedLegacyDefault() async {
    final templates = await db.select(db.workoutTemplates).get();
    if (templates.length != legacyDefaultTemplateNames.length) return false;
    final names = templates.map((t) => t.name).toSet();
    if (!names.containsAll(legacyDefaultTemplateNames)) return false;
    final days = await db.select(db.scheduleDays).get();
    final dayMap = {for (final d in days) d.weekday: d.templateId};
    if (dayMap[4] != null || dayMap[7] != null) return false;
    return true;
  }

  Stream<ProgramSnapshot> watchProgram() => db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.workoutTemplates,
          db.scheduleDays,
          db.templateExercises,
          db.templateSets,
          db.exercises,
        },
      )
      .watch()
      .asyncMap((_) => load());

  Future<ProgramSnapshot> load() => db.transaction(
    () async => ProgramSnapshot(
      templates:
          await (db.select(db.workoutTemplates)..orderBy([
                (t) => OrderingTerm.asc(t.position),
                (t) => OrderingTerm.asc(t.id),
              ]))
              .get(),
      days: await (db.select(
        db.scheduleDays,
      )..orderBy([(d) => OrderingTerm.asc(d.weekday)])).get(),
      entries: await db.select(db.templateExercises).get(),
      sets: await db.select(db.templateSets).get(),
      exercises: await db.select(db.exercises).get(),
    ),
  );

  Stream<List<Exercise>> watchExercises() => (db.select(
    db.exercises,
  )..orderBy([(e) => OrderingTerm.asc(e.name)])).watch();

  Future<int> saveExercise({
    int? id,
    required String name,
    required String muscles,
    required String equipment,
    required String type,
    String instructions = '',
  }) async {
    _text(name, 'Exercise name');
    _text(muscles, 'Muscle groups');
    _text(equipment, 'Equipment');
    if (!exerciseTypes.contains(type)) {
      throw ArgumentError('Choose an exercise type.');
    }
    return db.transaction(() async {
      final duplicates = await (db.select(
        db.exercises,
      )..where((e) => e.name.lower().equals(name.trim().toLowerCase()))).get();
      if (duplicates.any((e) => e.id != id)) {
        throw ArgumentError('An exercise with this name already exists.');
      }
      if (id == null) {
        return db
            .into(db.exercises)
            .insert(
              ExercisesCompanion.insert(
                name: name.trim(),
                muscleGroups: Value(muscles.trim()),
                category: Value(type),
                equipment: Value(equipment.trim()),
                instructions: Value(instructions.trim()),
                isCustom: const Value(true),
              ),
            );
      }
      final count =
          await (db.update(db.exercises)..where((e) => e.id.equals(id))).write(
            ExercisesCompanion(
              name: Value(name.trim()),
              muscleGroups: Value(muscles.trim()),
              category: Value(type),
              equipment: Value(equipment.trim()),
              instructions: Value(instructions.trim()),
            ),
          );
      if (count == 0) throw StateError('Exercise no longer exists.');
      return id;
    });
  }

  Future<void> deleteExercise(int id) => db.transaction(() async {
    final references = await (db.select(
      db.templateExercises,
    )..where((e) => e.exerciseId.equals(id))).get();
    if (references.isNotEmpty) {
      throw StateError(
        'Remove this exercise from workout templates before deleting it.',
      );
    }
    await (db.delete(db.exercises)..where((e) => e.id.equals(id))).go();
  });

  Future<int> saveTemplate({
    int? id,
    required String name,
    String notes = '',
  }) => db.transaction(() async {
    _text(name, 'Template name');
    if (id == null) {
      final templates = await db.select(db.workoutTemplates).get();
      final position = templates.fold(
        0,
        (n, t) => t.position >= n ? t.position + 1 : n,
      );
      return db
          .into(db.workoutTemplates)
          .insert(
            WorkoutTemplatesCompanion.insert(
              name: name.trim(),
              notes: Value(notes.trim()),
              position: Value(position),
            ),
          );
    }
    final count =
        await (db.update(
          db.workoutTemplates,
        )..where((t) => t.id.equals(id))).write(
          WorkoutTemplatesCompanion(
            name: Value(name.trim()),
            notes: Value(notes.trim()),
          ),
        );
    if (count == 0) throw StateError('Template no longer exists.');
    return id;
  });

  Future<void> deleteTemplate(int id) => db.transaction(() async {
    await (db.delete(db.workoutTemplates)..where((t) => t.id.equals(id))).go();
  });

  Future<void> assignDay(int weekday, int? templateId) async {
    if (weekday < 1 || weekday > 7) throw ArgumentError('Invalid weekday.');
    await db
        .into(db.scheduleDays)
        .insertOnConflictUpdate(
          ScheduleDaysCompanion.insert(
            weekday: Value(weekday),
            templateId: Value(templateId),
          ),
        );
  }

  Future<int> addExercise(int templateId, int exerciseId) =>
      db.transaction(() async {
        final existing = await (db.select(
          db.templateExercises,
        )..where((e) => e.templateId.equals(templateId))).get();
        final position = existing.fold(
          0,
          (n, e) => e.position >= n ? e.position + 1 : n,
        );
        final id = await db
            .into(db.templateExercises)
            .insert(
              TemplateExercisesCompanion.insert(
                templateId: templateId,
                exerciseId: exerciseId,
                position: position,
              ),
            );
        await db
            .into(db.templateSets)
            .insert(
              TemplateSetsCompanion.insert(templateExerciseId: id, position: 0),
            );
        return id;
      });

  Future<void> removeExercise(int entryId) async {
    await (db.delete(
      db.templateExercises,
    )..where((e) => e.id.equals(entryId))).go();
  }

  Future<void> replaceExercise(int entryId, int exerciseId) async {
    final count =
        await (db.update(db.templateExercises)
              ..where((e) => e.id.equals(entryId)))
            .write(TemplateExercisesCompanion(exerciseId: Value(exerciseId)));
    if (count == 0) throw StateError('Template exercise no longer exists.');
  }

  Future<void> saveSet({
    int? id,
    required int entryId,
    int? reps,
    int? repsMax,
    double? weightKg,
    double? assistanceKg,
    int? holdSeconds,
  }) => db.transaction(() async {
    if ([
      reps,
      repsMax,
      weightKg,
      assistanceKg,
      holdSeconds,
    ].any((n) => n != null && (!n.isFinite || n < 0))) {
      throw ArgumentError('Set targets must be finite, nonnegative numbers.');
    }
    if (repsMax != null && (reps == null || repsMax < reps)) {
      throw ArgumentError('Maximum reps must be at least minimum reps.');
    }
    if (id == null) {
      final sets = await (db.select(
        db.templateSets,
      )..where((s) => s.templateExerciseId.equals(entryId))).get();
      final position = sets.fold(
        0,
        (n, s) => s.position >= n ? s.position + 1 : n,
      );
      await db
          .into(db.templateSets)
          .insert(
            TemplateSetsCompanion.insert(
              templateExerciseId: entryId,
              position: position,
              reps: Value(reps),
              repsMax: Value(repsMax),
              weightKg: Value(weightKg),
              assistanceKg: Value(assistanceKg),
              holdSeconds: Value(holdSeconds),
            ),
          );
    } else {
      final count =
          await (db.update(db.templateSets)..where(
                (s) => s.id.equals(id) & s.templateExerciseId.equals(entryId),
              ))
              .write(
                TemplateSetsCompanion(
                  reps: Value(reps),
                  repsMax: Value(repsMax),
                  weightKg: Value(weightKg),
                  assistanceKg: Value(assistanceKg),
                  holdSeconds: Value(holdSeconds),
                ),
              );
      if (count == 0) throw StateError('Set no longer exists.');
    }
  });

  Future<void> deleteSet(int id) async {
    await (db.delete(db.templateSets)..where((s) => s.id.equals(id))).go();
  }

  Future<void> reorderTemplates(List<int> ids) => db.transaction(() async {
    final actual = (await db.select(db.workoutTemplates).get())
        .map((t) => t.id)
        .toSet();
    _order(ids, actual);
    for (var i = 0; i < ids.length; i++) {
      await (db.update(db.workoutTemplates)..where((t) => t.id.equals(ids[i])))
          .write(WorkoutTemplatesCompanion(position: Value(i)));
    }
  });

  Future<void> reorderExercises(int templateId, List<int> ids) =>
      db.transaction(() async {
        final actual =
            (await (db.select(
                  db.templateExercises,
                )..where((e) => e.templateId.equals(templateId))).get())
                .map((e) => e.id)
                .toSet();
        _order(ids, actual);
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.templateExercises)
                ..where((e) => e.id.equals(ids[i])))
              .write(TemplateExercisesCompanion(position: Value(i)));
        }
      });

  Future<void> reorderSets(int entryId, List<int> ids) =>
      db.transaction(() async {
        final actual =
            (await (db.select(
                  db.templateSets,
                )..where((s) => s.templateExerciseId.equals(entryId))).get())
                .map((s) => s.id)
                .toSet();
        _order(ids, actual);
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.templateSets)..where((s) => s.id.equals(ids[i])))
              .write(TemplateSetsCompanion(position: Value(i)));
        }
      });

  void _order(List<int> ids, Set<int> actual) {
    if (ids.length != actual.length ||
        ids.toSet().length != ids.length ||
        !actual.containsAll(ids)) {
      throw ArgumentError('The list changed. Reload and try again.');
    }
  }

  void _text(String value, String label) {
    if (value.trim().isEmpty || value.trim().length > 120) {
      throw ArgumentError('$label must contain 1 to 120 characters.');
    }
  }
}
