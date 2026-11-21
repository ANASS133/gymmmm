import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

QueryExecutor openConnection() => DatabaseConnection.delayed(() async {
  final result = await WasmDatabase.open(
    databaseName: 'forge',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.dart.js'),
  );

  if (!const bool.fromEnvironment('dart.vm.product')) {
    developer.log(
      'Storage: ${result.chosenImplementation.name}; '
      'unavailable browser features: '
      '${result.missingFeatures.map((feature) => feature.name).join(', ')}',
      name: 'FORGE.database.web',
    );
  }

  // Drift can fall back to volatile storage when browser persistence fails.
  // Reject that connection before the app can write any training data.
  if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
    await result.resolvedExecutor.close();
    throw StateError(
      'Persistent browser storage is unavailable. '
      'Check browser storage permissions and the Drift Web worker.',
    );
  }

  return result.resolvedExecutor;
}());

QueryExecutor? openInMemoryValidationConnection() => null;
