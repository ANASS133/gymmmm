import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import 'backup_service.dart';
import 'profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(databaseProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

final profileSettingsProvider = StreamProvider<ProfileSettings>(
  (ref) => ref.watch(profileRepositoryProvider).watchSettings(),
);

final bodyMeasurementsProvider = StreamProvider<List<BodyMeasurement>>(
  (ref) => ref.watch(profileRepositoryProvider).watchMeasurements(),
);

final progressPhotosProvider = StreamProvider<List<ProgressPhoto>>(
  (ref) => ref.watch(profileRepositoryProvider).watchPhotos(),
);
