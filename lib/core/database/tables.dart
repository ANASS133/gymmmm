// Drift evaluates column references inside check expressions during generation.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get category => text().withDefault(const Constant('strength'))();
  TextColumn get equipment =>
      text().withDefault(const Constant('bodyweight'))();
  TextColumn get instructions => text().withDefault(const Constant(''))();
  TextColumn get muscleGroups =>
      text().withDefault(const Constant('General'))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
}

class WorkoutTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get position => integer().withDefault(const Constant(0))();
}

class ScheduleDays extends Table {
  IntColumn get weekday => integer().check(weekday.isBetweenValues(1, 7))();
  IntColumn get templateId => integer().nullable().references(
    WorkoutTemplates,
    #id,
    onDelete: KeyAction.setNull,
  )();
  @override
  Set<Column> get primaryKey => {weekday};
}

class TemplateExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId => integer().references(
    WorkoutTemplates,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get position => integer().check(position.isBiggerOrEqualValue(0))();
}

class TemplateSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateExerciseId => integer().references(
    TemplateExercises,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get position => integer().check(position.isBiggerOrEqualValue(0))();
  IntColumn get reps =>
      integer().nullable().check(reps.isBiggerOrEqualValue(0))();
  IntColumn get repsMax => integer().nullable().check(
    repsMax.isBiggerOrEqualValue(0) &
        (reps.isNull() | repsMax.isBiggerOrEqual(reps)),
  )();
  RealColumn get weightKg =>
      real().nullable().check(weightKg.isBiggerOrEqualValue(0))();
  RealColumn get assistanceKg =>
      real().nullable().check(assistanceKg.isBiggerOrEqualValue(0))();
  IntColumn get holdSeconds =>
      integer().nullable().check(holdSeconds.isBiggerOrEqualValue(0))();
}

// Names and exercise details are snapshots, independent of program edits.
class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  // A unique slot protects new active sessions even across database connections.
  IntColumn get activeSlot =>
      integer().nullable().check(activeSlot.equals(1))();
}

class SessionExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().nullable().references(
    Exercises,
    #id,
    onDelete: KeyAction.setNull,
  )();
  // Snapshot identity survives deletion of a library exercise (the FK may clear).
  IntColumn get historyKey => integer().nullable()();
  // Stable exercise identifier from mastery level JSON (e.g. "standard_pushup").
  TextColumn get masteryExerciseId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get equipment => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get position => integer().check(position.isBiggerOrEqualValue(0))();
}

class SessionSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionExerciseId => integer().references(
    SessionExercises,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get position => integer().check(position.isBiggerOrEqualValue(0))();
  IntColumn get reps =>
      integer().nullable().check(reps.isBiggerOrEqualValue(0))();
  RealColumn get weightKg =>
      real().nullable().check(weightKg.isBiggerOrEqualValue(0))();
  RealColumn get assistanceKg =>
      real().nullable().check(assistanceKg.isBiggerOrEqualValue(0))();
  IntColumn get holdSeconds =>
      integer().nullable().check(holdSeconds.isBiggerOrEqualValue(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  RealColumn get rpe => real().nullable().check(
    rpe.isBiggerOrEqualValue(0) & rpe.isSmallerOrEqualValue(10),
  )();
  RealColumn get rir => real().nullable().check(
    rir.isBiggerOrEqualValue(0) & rir.isSmallerOrEqualValue(10),
  )();
  IntColumn get targetReps => integer().nullable()();
  IntColumn get targetRepsMax => integer().nullable()();
  RealColumn get targetWeightKg => real().nullable()();
  RealColumn get targetAssistanceKg => real().nullable()();
  IntColumn get targetHoldSeconds => integer().nullable()();
}

class BodyMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get bodyweightKg =>
      real().nullable().check(bodyweightKg.isBiggerThanValue(0))();
  RealColumn get chestCm =>
      real().nullable().check(chestCm.isBiggerThanValue(0))();
  RealColumn get waistCm =>
      real().nullable().check(waistCm.isBiggerThanValue(0))();
  RealColumn get hipsCm =>
      real().nullable().check(hipsCm.isBiggerThanValue(0))();
  RealColumn get armCm => real().nullable().check(armCm.isBiggerThanValue(0))();
  RealColumn get thighCm =>
      real().nullable().check(thighCm.isBiggerThanValue(0))();
}

class ProgressPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get localPath => text()();
  BlobColumn get imageData => blob().nullable()();
  TextColumn get mimeType => text().withDefault(const Constant('image/jpeg'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

class LevelAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get trackId => text().withLength(min: 1, max: 64)();
  TextColumn get levelId => text().withLength(min: 1, max: 64)();
  IntColumn get levelNumber => integer()();
  IntColumn get levelVersion => integer().withDefault(const Constant(1))();
  IntColumn get sessionId => integer().nullable().references(
    WorkoutSessions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  BoolColumn get isPassed => boolean().withDefault(const Constant(false))();
  BoolColumn get isAbandoned => boolean().withDefault(const Constant(false))();
  TextColumn get evaluationNotes => text().withDefault(const Constant(''))();
}

class LevelProgressRecords extends Table {
  TextColumn get trackId => text().withLength(min: 1, max: 64)();
  TextColumn get levelId => text().withLength(min: 1, max: 64)();
  IntColumn get levelNumber => integer()();
  BoolColumn get isUnlocked => boolean().withDefault(const Constant(false))();
  BoolColumn get isPassed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get unlockedAt => dateTime().nullable()();
  DateTimeColumn get passedAt => dateTime().nullable()();
  IntColumn get attemptsCount => integer().withDefault(const Constant(0))();
  IntColumn get bestAttemptId => integer().nullable()();
  TextColumn get completionStatus =>
      text().withDefault(const Constant('locked'))();
  IntColumn get autoSkippedByAttemptId => integer().nullable()();
  IntColumn get autoSkippedBySessionId => integer().nullable()();
  TextColumn get autoSkipReason => text().nullable()();

  @override
  Set<Column> get primaryKey => {trackId, levelId};
}

class TrackMetadataRecords extends Table {
  TextColumn get trackId => text().withLength(min: 1, max: 64)();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get contentHash => text().withDefault(const Constant(''))();
  DateTimeColumn get lastImportedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {trackId};
}

class ExerciseBaselines extends Table {
  TextColumn get exerciseId => text().withLength(min: 1, max: 64)();
  RealColumn get workingWeightKg =>
      real().check(workingWeightKg.isBiggerOrEqualValue(0))();
  IntColumn get referenceSets => integer()
      .withDefault(const Constant(3))
      .check(referenceSets.isBiggerThanValue(0))();
  IntColumn get referenceReps => integer()
      .withDefault(const Constant(8))
      .check(referenceReps.isBiggerThanValue(0))();
  TextColumn get loadType => text().withLength(min: 1, max: 32)();
  RealColumn get barWeightKg => real().nullable()();
  TextColumn get availablePlatesCsv => text().nullable()();
  TextColumn get availableDumbbellsCsv => text().nullable()();
  RealColumn get machineIncrementKg => real().nullable()();
  DateTimeColumn get configuredAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {exerciseId};
}
