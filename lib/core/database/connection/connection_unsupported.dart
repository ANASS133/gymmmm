import 'package:drift/drift.dart';

QueryExecutor openConnection() => LazyDatabase(() async {
  throw UnsupportedError(
    'Native SQLite is not supported on this platform. FORGE is an Android/native application.',
  );
});

QueryExecutor? openInMemoryValidationConnection() => null;
