import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/core/theme/forge_theme.dart';
import 'package:forge_fitness/features/history/data/history_providers.dart';
import 'package:forge_fitness/features/history/data/history_repository.dart';
import 'package:forge_fitness/features/history/data/training_archive.dart';
import 'package:forge_fitness/features/history/presentation/history_calendar.dart';
import 'package:forge_fitness/features/history/presentation/history_screen.dart';
import 'package:forge_fitness/features/history/presentation/session_detail_screen.dart';
import 'package:forge_fitness/features/progress/presentation/progress_screen.dart';

import 'analytics_fixtures.dart';

class _HistoryUiRepository extends HistoryRepository {
  _HistoryUiRepository(super.db);
  final changes = StreamController<TrainingArchive>.broadcast();
  late TrainingArchive archive;
  int? deleted;
  String? savedNotes;
  List<SessionSet>? savedSets;
  @override
  Stream<TrainingArchive> watchArchive() async* {
    yield archive;
    yield* changes.stream;
  }

  void publish(TrainingArchive value) {
    archive = value;
    changes.add(value);
  }

  @override
  Future<void> deleteSession(int id) async {
    deleted = id;
    publish(
      TrainingArchive(
        archive.workouts.where((w) => w.session.id != id).toList(),
      ),
    );
  }

  @override
  Future<void> save({
    required CompletedWorkout original,
    required String name,
    required String notes,
    required DateTime completedAt,
    required List<SessionSet> sets,
  }) async {
    savedNotes = notes;
    savedSets = [...sets];
    final edited = CompletedWorkout(
      session: original.session.copyWith(
        name: name,
        notes: notes,
        completedAt: Value(completedAt),
      ),
      exercises: original.exercises,
      sets: sets,
    );
    publish(
      archiveOf([
        for (final workout in archive.workouts)
          workout.session.id == original.session.id ? edited : workout,
      ]),
    );
  }
}

void main() {
  late _HistoryUiRepository repo;
  late CompletedWorkout push, pull;
  setUp(() {
    repo = _HistoryUiRepository(
      AppDatabase.forTesting(NativeDatabase.memory()),
    );
    final today = trainingDay(DateTime.now());
    push = recordedWorkout(
      id: 1,
      date: today,
      equipment: 'Dumbbells',
      exerciseName: 'Dumbbell Press',
      sets: [loggedSet(reps: 8, kg: 20)],
    );
    pull = recordedWorkout(
      id: 2,
      date: DateTime(today.year, today.month, today.day - 1),
      workoutName: 'Pull',
      identity: 2,
      exerciseName: 'Pull-up',
      equipment: 'Pull-up bar',
      category: 'Calisthenics',
      sets: [loggedSet(reps: 10)],
    );
    repo.archive = archiveOf([push, pull]);
  });
  tearDown(() async {
    await repo.changes.close();
    await repo.db.close();
  });

  Future<void> mount(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [historyRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: ForgeTheme.dark,
          home: Scaffold(body: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> details(WidgetTester tester) async {
    await mount(
      tester,
      Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => const SessionDetailScreen(sessionId: 1),
              ),
            ),
            child: const Text('Open session'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open session'));
    await tester.pumpAndSettle();
  }

  testWidgets('Calendar highlights recorded days and navigates by month', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final day = push.day;
      var month = DateTime(day.year, day.month);
      DateTime? selected;
      await mount(
        tester,
        StatefulBuilder(
          builder: (context, update) => HistoryCalendar(
            month: month,
            groups: repo.archive.byDay,
            selected: selected,
            onMonth: (value) => update(() => month = value),
            onDay: (value) => update(() => selected = value),
          ),
        ),
      );
      await tester.tap(
        find.bySemanticsLabel(
          RegExp('${trainingDateLabel(day)}, 1 completed workouts'),
        ),
      );
      await tester.pumpAndSettle();
      expect(selected, day);
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(month, DateTime(day.year, day.month - 1));
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(month, DateTime(day.year, day.month));
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'History filters by workout type and opens persisted session details',
    (tester) async {
      await mount(tester, const HistoryScreen());
      await tester.tap(find.text('All workout types'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pull').last);
      await tester.pumpAndSettle();
      final entry = find.byKey(const ValueKey('history-2'));
      await tester.scrollUntilVisible(
        entry,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('history-1')), findsNothing);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.text('Session details'), findsOneWidget);
      expect(find.text('Pull-up'), findsOneWidget);
      expect(find.text('10 reps'), findsOneWidget);
    },
  );

  testWidgets(
    'Historical edit keeps independent numeric fields, requires completion and saves notes',
    (tester) async {
      await details(tester);
      await tester.tap(find.text('Edit session'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Session notes'),
        'Updated note',
      );
      final reps = find.byKey(const ValueKey('set-1000-reps'));
      await tester.scrollUntilVisible(
        reps,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(reps, '10');
      await tester.enterText(
        find.byKey(const ValueKey('set-1000-weightKg')),
        '22.5',
      );
      await tester.pumpAndSettle();
      expect(find.text('SET 1 / INCOMPLETE'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Complete set'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(repo.savedNotes, 'Updated note');
      expect(
        (
          repo.savedSets!.single.reps,
          repo.savedSets!.single.weightKg,
          repo.savedSets!.single.isCompleted,
        ),
        (10, 22.5, true),
      );
      expect(repo.archive.session(1)!.exercises.single.name, 'Dumbbell Press');
      expect(find.text('Session details'), findsOneWidget);
    },
  );

  testWidgets('Deleting history requires confirmation', (tester) async {
    await details(tester);
    await tester.tap(find.text('Delete session'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repo.deleted, 1);
    expect(repo.archive.session(1), isNull);
    expect(find.text('Open session'), findsOneWidget);
  });

  testWidgets(
    'Chart uses actual loads and refreshes after edits and deletion',
    (tester) async {
      await mount(
        tester,
        ProgressScreen(
          initialExerciseKey: exerciseHistoryKey(push.exercises.single),
        ),
      );
      await tester.scrollUntilVisible(
        find.byType(LineChart),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      var chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineBarsData.single.spots.single.y, 20);
      expect(chart.data.lineBarsData.single.spots, hasLength(1));
      await tester.tapAt(tester.getCenter(find.byType(LineChart)));
      await tester.pumpAndSettle();
      final updated = CompletedWorkout(
        session: push.session,
        exercises: push.exercises,
        sets: [push.sets.single.copyWith(weightKg: const Value(30))],
      );
      repo.publish(archiveOf([updated, pull]));
      await tester.pumpAndSettle();
      chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineBarsData.single.spots.single.y, 30);
      repo.publish(const TrainingArchive([]));
      await tester.pumpAndSettle();
      expect(find.text('Every session builds the picture'), findsOneWidget);
      expect(find.byType(LineChart), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Exercise history search and responsive charts work with large text',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await mount(tester, const ProgressScreen());
      await tester.tap(find.widgetWithText(ListTile, 'Dumbbell Press'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Search exercise history'),
        'Pull',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Pull-up'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(LineChart),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester
            .widget<LineChart>(find.byType(LineChart))
            .data
            .lineBarsData
            .single
            .spots
            .single
            .y,
        10,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
