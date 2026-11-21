import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/app/forge_app.dart';
import 'package:forge_fitness/core/database/database_providers.dart';
import 'package:forge_fitness/features/program/data/program_providers.dart';
import 'package:forge_fitness/features/workout/data/workout_providers.dart';
import 'package:forge_fitness/features/history/data/history_providers.dart';
import 'package:forge_fitness/features/history/data/training_archive.dart';

import 'program_fixtures.dart';

void main() {
  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseReadyProvider.overrideWith((ref) async {}),
          completedSessionsProvider.overrideWith((ref) => Stream.value([])),
          activeSessionProvider.overrideWith((ref) => Stream.value(null)),
          trainingArchiveProvider.overrideWith(
            (ref) => Stream.value(const TrainingArchive([])),
          ),
          programProvider.overrideWith((ref) => Stream.value(programFixture)),
          exerciseLibraryProvider.overrideWith(
            (ref) => Stream.value(libraryFixture),
          ),
        ],
        child: const ForgeApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Phone navigation opens all five destinations', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await mount(tester);
    expect(find.text('FORGE'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('0 sessions'), findsOneWidget);
    final destinations = {
      'Workout': 'A program that moves with you.',
      'Progress': 'Every session builds the picture',
      'History': 'Workout history',
      'Profile': 'Your training data, under your control.',
      'Home': 'Make your\nnext rep count.',
    };
    for (final entry in destinations.entries) {
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Wide layout uses a rail and supports large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await mount(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your training data, under your control.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Database startup failure can be retried', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseReadyProvider.overrideWith((ref) async {
            if (attempts++ == 0) throw StateError('Unavailable');
          }),
          completedSessionsProvider.overrideWith((ref) => Stream.value([])),
          activeSessionProvider.overrideWith((ref) => Stream.value(null)),
          trainingArchiveProvider.overrideWith(
            (ref) => Stream.value(const TrainingArchive([])),
          ),
          programProvider.overrideWith((ref) => Stream.value(programFixture)),
          exerciseLibraryProvider.overrideWith(
            (ref) => Stream.value(libraryFixture),
          ),
        ],
        child: const ForgeApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Unable to open local storage'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Make your\nnext rep count.'), findsOneWidget);
  });
}
