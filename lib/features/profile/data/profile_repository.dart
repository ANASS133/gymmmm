import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

enum WeightUnit { kilograms, pounds }

enum ForgeThemePreference { light, dark, black }

class ProfileSettings {
  const ProfileSettings({
    this.weightUnit = WeightUnit.kilograms,
    this.theme = ForgeThemePreference.dark,
    this.defaultBarKg = 20,
    this.confirmWorkoutFinish = true,
  });

  final WeightUnit weightUnit;
  final ForgeThemePreference theme;
  final double defaultBarKg;
  final bool confirmWorkoutFinish;

  factory ProfileSettings.fromRows(List<AppSetting> rows) {
    final values = {for (final row in rows) row.key: row.value};
    return ProfileSettings(
      weightUnit: values['weightUnit'] == 'lb'
          ? WeightUnit.pounds
          : WeightUnit.kilograms,
      theme: switch (values['theme']) {
        'light' => ForgeThemePreference.light,
        'black' => ForgeThemePreference.black,
        _ => ForgeThemePreference.dark,
      },
      defaultBarKg: double.tryParse(values['defaultBarKg'] ?? '') ?? 20,
      confirmWorkoutFinish: values['confirmWorkoutFinish'] != 'false',
    );
  }
}

class ProfileRepository {
  ProfileRepository(this.db);

  final AppDatabase db;

  Stream<List<BodyMeasurement>> watchMeasurements() => (db.select(
    db.bodyMeasurements,
  )..orderBy([(row) => OrderingTerm.desc(row.recordedAt)])).watch();

  Stream<List<ProgressPhoto>> watchPhotos() => (db.select(
    db.progressPhotos,
  )..orderBy([(row) => OrderingTerm.desc(row.recordedAt)])).watch();

  Stream<ProfileSettings> watchSettings() =>
      db.select(db.appSettings).watch().map(ProfileSettings.fromRows);

  Future<void> saveMeasurement({
    int? id,
    required DateTime recordedAt,
    double? bodyweightKg,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? armCm,
    double? thighCm,
  }) async {
    final companion = BodyMeasurementsCompanion(
      id: id == null ? const Value.absent() : Value(id),
      recordedAt: Value(recordedAt),
      bodyweightKg: Value(bodyweightKg),
      chestCm: Value(chestCm),
      waistCm: Value(waistCm),
      hipsCm: Value(hipsCm),
      armCm: Value(armCm),
      thighCm: Value(thighCm),
    );
    if (id == null) {
      await db.into(db.bodyMeasurements).insert(companion);
    } else {
      await (db.update(
        db.bodyMeasurements,
      )..where((row) => row.id.equals(id))).write(companion);
    }
  }

  Future<void> deleteMeasurement(int id) =>
      (db.delete(db.bodyMeasurements)..where((row) => row.id.equals(id))).go();

  Future<void> addPhoto({
    required DateTime recordedAt,
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String notes = '',
  }) => db
      .into(db.progressPhotos)
      .insert(
        ProgressPhotosCompanion.insert(
          recordedAt: recordedAt,
          localPath: fileName,
          imageData: Value(bytes),
          mimeType: Value(mimeType),
          notes: Value(notes),
        ),
      );

  Future<void> deletePhoto(int id) =>
      (db.delete(db.progressPhotos)..where((row) => row.id.equals(id))).go();

  Future<void> saveSetting(String key, String value) => db
      .into(db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: key, value: value),
      );
}
