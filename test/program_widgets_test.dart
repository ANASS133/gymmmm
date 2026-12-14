import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/core/theme/forge_theme.dart';
import 'package:forge_fitness/features/program/data/program_providers.dart';
import 'package:forge_fitness/features/program/data/program_repository.dart';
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
