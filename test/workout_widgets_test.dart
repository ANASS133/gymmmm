import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/core/theme/forge_theme.dart';
import 'package:forge_fitness/features/program/data/program_providers.dart';
import 'package:forge_fitness/features/workout/data/workout_providers.dart';
import 'package:forge_fitness/features/workout/data/workout_repository.dart';
import 'package:forge_fitness/features/workout/presentation/workout_launcher.dart';
import 'package:forge_fitness/features/workout/presentation/workout_session_screen.dart';

import 'program_fixtures.dart';

class _UiRepository extends WorkoutRepository {
  _UiRepository(super.db);
  final changes = StreamController<WorkoutSnapshot?>.broadcast();
  WorkoutSnapshot snapshot = WorkoutSnapshot(
    session: WorkoutSession(
      id: 10,
      name: 'Push day',
      startedAt: DateTime(2026, 1, 2),
      notes: '',
      activeSlot: 1,
    ),
    exercises: const [
      SessionExercise(
        id: 20,
        sessionId: 10,
        exerciseId: 1,
        historyKey: 1,
        name: 'Dumbbell Press',
        category: 'Strength',
        equipment: 'Dumbbells',
        notes: '',
        position: 0,
      ),
    ],
    sets: const [
      SessionSet(
        id: 30,
        sessionExerciseId: 20,
        position: 0,
        targetReps: 6,
        targetRepsMax: 10,
        targetWeightKg: 15,
        isCompleted: false,
      ),
    ],
    previous: {
      1: PreviousPerformance(
        name: 'Earlier push',
        equipment: 'Dumbbells',
        completedAt: DateTime(2026, 1, 1),
        sets: const [
          SessionSet(
            id: 99,
            sessionExerciseId: 98,
            position: 0,
            reps: 8,
            weightKg: 12.5,
            isCompleted: true,
          ),
        ],
      ),
    },
  );
  final editedFields = <SetField>[];
  int? startedTemplate;
  bool finished = false, discarded = false;
  @override
  Stream<WorkoutSnapshot?> watchSession(int id) async* {
    yield snapshot;
    yield* changes.stream;
  }

  @override
  Future<WorkoutSnapshot?> load(int id) async => discarded ? null : snapshot;
  @override
  Future<int> start(int templateId) async {
    startedTemplate = templateId;
    return 10;
  }

  @override
  Future<void> updateField(
    int sessionId,
    int setId,
    SetField field,
    num? value,
  ) async {
    editedFields.add(field);
    final set = snapshot.sets.single;
    final updated = switch (field) {
      SetField.reps => set.copyWith(
        reps: Value(value as int?),
        isCompleted: false,
      ),
      SetField.weightKg => set.copyWith(
        weightKg: Value(value?.toDouble()),
        isCompleted: false,
      ),
      SetField.assistanceKg => set.copyWith(
        assistanceKg: Value(value?.toDouble()),
        isCompleted: false,
      ),
      SetField.holdSeconds => set.copyWith(
        holdSeconds: Value(value as int?),
        isCompleted: false,
      ),
    };
    _emit([updated]);
  }

  @override
  Future<void> setCompleted(int sessionId, int setId, bool completed) async =>
      _emit([snapshot.sets.single.copyWith(isCompleted: completed)]);
  void _emit(List<SessionSet> sets) {
    snapshot = WorkoutSnapshot(
      session: snapshot.session,
      exercises: snapshot.exercises,
      sets: sets,
      previous: snapshot.previous,
    );
    changes.add(snapshot);
  }

  @override
  Future<void> finish(int sessionId) async {
    finished = true;
  }

  @override
  Future<void> discard(int sessionId) async {
    discarded = true;
    changes.add(null);
  }
}

void main() {
  late _UiRepository repo;
  setUp(
    () => repo = _UiRepository(AppDatabase.forTesting(NativeDatabase.memory())),
  );
  tearDown(() async {
    await repo.changes.close();
    await repo.db.close();
  });

  Future<void> mount(
    WidgetTester tester, {
    bool launcher = false,
    bool active = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workoutRepositoryProvider.overrideWithValue(repo),
          activeSessionProvider.overrideWith(
            (ref) => Stream.value(active ? repo.snapshot.session : null),
          ),
          programProvider.overrideWith((ref) => Stream.value(programFixture)),
        ],
        child: MaterialApp(
          theme: ForgeTheme.dark,
          home: Scaffold(
            body: launcher
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: WorkoutLauncher(),
                  )
                : Builder(
                    builder: (context) => Center(
                      child: FilledButton(
                        onPressed: () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const WorkoutSessionScreen(sessionId: 10),
                          ),
                        ),
                        child: const Text('Open workout'),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (!launcher) {
      await tester.tap(find.text('Open workout'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets(
    'Numeric inputs autosave actuals and completion requires a separate tap',
    (tester) async {
      await mount(tester);
      expect(find.text('INCOMPLETE', findRichText: true), findsNothing);
      expect(find.text('SET 1 / INCOMPLETE'), findsOneWidget);
      expect(
        find.text('Enter the weight of ONE dumbbell, in kilograms.'),
        findsOneWidget,
      );
      final reps = find.byKey(const ValueKey('set-30-reps'));
      expect(tester.widget<TextField>(reps).controller!.text, isEmpty);
      await tester.enterText(reps, '8');
      await tester.pumpAndSettle();
      final weight = find.byKey(const ValueKey('set-30-weightKg'));
      await tester.enterText(weight, '17.5');
      await tester.pumpAndSettle();
      expect(repo.snapshot.sets.single.reps, 8);
      expect(repo.snapshot.sets.single.weightKg, 17.5);
      expect(repo.snapshot.sets.single.isCompleted, isFalse);
      await tester.ensureVisible(find.text('Complete set'));
      await tester.tap(find.text('Complete set'));
      await tester.pumpAndSettle();
      expect(find.text('SET 1 / COMPLETED'), findsOneWidget);
      await tester.ensureVisible(reps);
      await tester.enterText(reps, '9');
      await tester.pumpAndSettle();
      expect(repo.snapshot.sets.single.isCompleted, isFalse);
      expect(find.text('SET 1 / INCOMPLETE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Invalid numeric text stays visible and is not sent to storage', (
    tester,
  ) async {
    await mount(tester);
    await tester.enterText(find.byKey(const ValueKey('set-30-reps')), '-2');
    await tester.pumpAndSettle();
    expect(repo.editedFields, isEmpty);
    expect(find.text('Use whole numbers >= 0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Finish workout'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();
    expect(repo.finished, isFalse);
    expect(find.text('Finish workout?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Previous performance shows actual load per dumbbell', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.text('Previous performance'));
    await tester.pumpAndSettle();
    expect(find.text('Set 1: 8 reps / 12.5 kg per dumbbell'), findsOneWidget);
  });

  testWidgets('Finishing requires confirmation and preserves actual values', (
    tester,
  ) async {
    await mount(tester);
    await tester.enterText(find.byKey(const ValueKey('set-30-reps')), '8');
    await tester.enterText(find.byKey(const ValueKey('set-30-weightKg')), '15');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Complete set'));
    await tester.tap(find.text('Complete set'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Finish workout'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();
    expect(find.text('Finish workout?'), findsOneWidget);
    expect(repo.finished, isFalse);
    await tester.tap(find.text('Keep training'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish workout'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Finish workout'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.finished, isTrue);
    expect(find.text('Open workout'), findsOneWidget);
  });

  testWidgets(
    'Discard cancels safely, then removes only the session when confirmed',
    (tester) async {
      await mount(tester);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(repo.discarded, isFalse);
      await tester.tap(find.text('Keep training'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard workout'));
      await tester.pumpAndSettle();
      expect(repo.discarded, isTrue);
      expect(find.text('Open workout'), findsOneWidget);
    },
  );

  testWidgets(
    'Home status resumes an active session without creating another',
    (tester) async {
      await mount(tester, launcher: true, active: true);
      expect(find.text('IN PROGRESS'), findsOneWidget);
      await tester.tap(find.text('Resume workout'));
      await tester.pumpAndSettle();
      expect(find.text('Push day'), findsOneWidget);
      expect(repo.startedTemplate, isNull);
    },
  );

  testWidgets('Manual template selection starts a persistent session', (
    tester,
  ) async {
    await mount(tester, launcher: true);
    await tester.tap(find.text('Choose template'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pull + Calisthenics').last);
    await tester.pumpAndSettle();
    expect(repo.startedTemplate, 1);
    expect(find.text('Push day'), findsOneWidget);
  });

  testWidgets('Static holds use manual seconds and support large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    repo.snapshot = WorkoutSnapshot(
      session: repo.snapshot.session,
      exercises: const [
        SessionExercise(
          id: 20,
          sessionId: 10,
          exerciseId: 1,
          historyKey: 1,
          name: 'L-sit',
          category: 'Skill',
          equipment: 'Parallettes',
          notes: '',
          position: 0,
        ),
      ],
      sets: const [
        SessionSet(
          id: 30,
          sessionExerciseId: 20,
          position: 0,
          targetHoldSeconds: 20,
          isCompleted: false,
        ),
      ],
      previous: const {},
    );
    await mount(tester);
    final hold = find.byKey(const ValueKey('set-30-holdSeconds'));
    await tester.ensureVisible(hold);
    await tester.enterText(hold, '15');
    await tester.pumpAndSettle();
    expect(repo.snapshot.sets.single.holdSeconds, 15);
    expect(repo.snapshot.sets.single.isCompleted, isFalse);
    await tester.ensureVisible(find.text('Complete set'));
    await tester.tap(find.text('Complete set'));
    await tester.pumpAndSettle();
    expect(repo.snapshot.sets.single.isCompleted, isTrue);
    expect(tester.takeException(), isNull);
  });
}
