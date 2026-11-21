import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/core/theme/forge_theme.dart';
import 'package:forge_fitness/features/program/data/program_providers.dart';
import 'package:forge_fitness/features/program/data/program_repository.dart';
import 'package:forge_fitness/features/program/presentation/exercise_library_screen.dart';
import 'package:forge_fitness/features/program/presentation/template_editor_screen.dart';
import 'package:forge_fitness/features/program/presentation/weekly_schedule.dart';

import 'program_fixtures.dart';

class _RecordingRepository extends ProgramRepository {
  _RecordingRepository(super.db);
  String? savedName, savedMuscles;
  int? assignedDay, assignedTemplate;
  int? savedReps, savedMax, savedHold;
  bool exerciseSaved = false, setSaved = false;

  @override
  Future<int> saveExercise({
    int? id,
    required String name,
    required String muscles,
    required String equipment,
    required String type,
    String instructions = '',
  }) async {
    savedName = name;
    savedMuscles = muscles;
    exerciseSaved = true;
    return id ?? 4;
  }

  @override
  Future<void> assignDay(int weekday, int? templateId) async {
    assignedDay = weekday;
    assignedTemplate = templateId;
  }

  @override
  Future<void> saveSet({
    int? id,
    required int entryId,
    int? reps,
    int? repsMax,
    double? weightKg,
    double? assistanceKg,
    int? holdSeconds,
  }) async {
    savedReps = reps;
    savedMax = repsMax;
    savedHold = holdSeconds;
    setSaved = true;
  }
}

void main() {
  late _RecordingRepository repo;
  setUp(
    () => repo = _RecordingRepository(
      AppDatabase.forTesting(NativeDatabase.memory()),
    ),
  );
  tearDown(() => repo.db.close());

  Future<void> mount(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          programRepositoryProvider.overrideWithValue(repo),
          programProvider.overrideWith((ref) => Stream.value(programFixture)),
          exerciseLibraryProvider.overrideWith(
            (ref) => Stream.value(libraryFixture),
          ),
        ],
        child: MaterialApp(
          theme: ForgeTheme.dark,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Library filters exercise type and equipment on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await mount(tester, const ExerciseLibraryScreen());
      await tester.tap(find.text('All types'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skill').last);
      await tester.pumpAndSettle();
      expect(find.text('Handstand'), findsOneWidget);
      expect(find.text('Pull-up'), findsNothing);
      await tester.ensureVisible(find.text('All equipment'));
      await tester.tap(find.text('All equipment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wall').last);
      await tester.pumpAndSettle();
      expect(find.text('Handstand'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Library searches muscles, filters custom exercises, and clears empty results',
    (tester) async {
      await mount(tester, const ExerciseLibraryScreen());
      await tester.enterText(find.byType(TextField), 'biceps');
      await tester.pumpAndSettle();
      expect(find.text('Pull-up'), findsOneWidget);
      expect(find.text('Handstand'), findsNothing);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom only'));
      await tester.pumpAndSettle();
      expect(find.text('Custom Row'), findsOneWidget);
      expect(find.text('Pull-up'), findsNothing);
      await tester.enterText(find.byType(TextField), 'missing exercise');
      await tester.pumpAndSettle();
      expect(find.text('No exercises found'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Pull-up'), findsOneWidget);
      expect(find.text('Handstand'), findsOneWidget);
    },
  );

  testWidgets(
    'Custom exercise form validates required fields and submits entered values',
    (tester) async {
      await mount(tester, const ExerciseLibraryScreen());
      await tester.tap(find.byTooltip('Create custom exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsNWidgets(3));
      expect(repo.exerciseSaved, isFalse);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Ring Row',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Muscle groups'),
        'Back, Biceps',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Equipment'),
        'Rings',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.savedName, 'Ring Row');
      expect(repo.savedMuscles, 'Back, Biceps');
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets('Weekday can be changed to rest without changing a template', (
    tester,
  ) async {
    await mount(
      tester,
      const SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: WeeklySchedule(program: programFixture),
        ),
      ),
    );
    await tester.tap(find.text('Tuesday'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Rest day'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.assignedDay, 2);
    expect(repo.assignedTemplate, isNull);
  });

  testWidgets(
    'Template editor shows ranges and saves a manually entered hold target',
    (tester) async {
      await mount(tester, const TemplateEditorScreen(templateId: 1));
      await tester.ensureVisible(find.text('4-8 reps'));
      await tester.tap(find.text('4-8 reps'));
      await tester.pumpAndSettle();
      expect(find.text('Edit set target'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Minimum reps'),
        '6',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Maximum reps'),
        '12',
      );
      final hold = find.widgetWithText(TextFormField, 'Hold (seconds, manual)');
      await tester.ensureVisible(hold);
      await tester.enterText(hold, '20');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.setSaved, isTrue);
      expect(repo.savedReps, 6);
      expect(repo.savedMax, 12);
      expect(repo.savedHold, 20);
      expect(tester.takeException(), isNull);
    },
  );
}
