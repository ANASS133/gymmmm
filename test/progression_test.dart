import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/core/theme/forge_theme.dart';
import 'package:forge_fitness/features/history/data/history_providers.dart';
import 'package:forge_fitness/features/history/data/training_archive.dart';
import 'package:forge_fitness/features/progress/data/progression_models.dart';
import 'package:forge_fitness/features/progress/presentation/progression_section_card.dart';
import 'package:forge_fitness/features/progress/presentation/push_up_mastery_screen.dart';
import 'package:forge_fitness/features/progress/presentation/pull_up_mastery_screen.dart';

void main() {
  group('Progression Evaluation Logic', () {
    test('Default empty archive: Section 1 unlocked, sections 2-4 locked', () {
      const archive = TrainingArchive([]);

      final pushUps = evaluateCategoryProgression(
        pushUpProgressionDef,
        archive,
      );
      expect(pushUps.sections, hasLength(4));
      expect(pushUps.sections[0].isUnlocked, isTrue);
      expect(pushUps.sections[0].isCompleted, isFalse);
      expect(pushUps.sections[1].isUnlocked, isFalse);
      expect(pushUps.sections[2].isUnlocked, isFalse);
      expect(pushUps.sections[3].isUnlocked, isFalse);

      final pullUps = evaluateCategoryProgression(
        pullUpProgressionDef,
        archive,
      );
      expect(pullUps.sections, hasLength(4));
      expect(pullUps.sections[0].isUnlocked, isTrue);
      expect(pullUps.sections[0].isCompleted, isFalse);
      expect(pullUps.sections[1].isUnlocked, isFalse);
      expect(pullUps.sections[2].isUnlocked, isFalse);
      expect(pullUps.sections[3].isUnlocked, isFalse);
    });

    test('Partial completion does NOT unlock Section 2', () {
      // Complete only Wall Push-ups (3x10), but Incline Push-ups not done
      final workout = CompletedWorkout(
        session: WorkoutSession(
          id: 1,
          name: 'Calisthenics',
          startedAt: DateTime(2026, 3, 1),
          completedAt: DateTime(2026, 3, 1, 10, 30),
          notes: '',
        ),
        exercises: const [
          SessionExercise(
            id: 10,
            sessionId: 1,
            exerciseId: 1,
            name: 'Wall Push-ups',
            category: 'Calisthenics',
            equipment: 'Wall',
            notes: '',
            position: 0,
          ),
        ],
        sets: const [
          SessionSet(
            id: 101,
            sessionExerciseId: 10,
            position: 0,
            reps: 10,
            isCompleted: true,
          ),
          SessionSet(
            id: 102,
            sessionExerciseId: 10,
            position: 1,
            reps: 10,
            isCompleted: true,
          ),
          SessionSet(
            id: 103,
            sessionExerciseId: 10,
            position: 2,
            reps: 12,
            isCompleted: true,
          ),
        ],
      );

      final archive = TrainingArchive([workout]);
      final pushUps = evaluateCategoryProgression(
        pushUpProgressionDef,
        archive,
      );

      expect(pushUps.sections[0].isUnlocked, isTrue);
      expect(
        pushUps.sections[0].exercises[0].isCompleted,
        isTrue,
      ); // Wall Push-ups done
      expect(
        pushUps.sections[0].exercises[1].isCompleted,
        isFalse,
      ); // Incline not done
      expect(pushUps.sections[0].isCompleted, isFalse);
      expect(pushUps.sections[1].isUnlocked, isFalse); // Stays locked!
    });

    test(
      'Completing Section 1 unlocks Section 2, while Sections 3-4 stay locked',
      () {
        final sessionDate = DateTime(2026, 3, 2, 11, 0);
        final workout = CompletedWorkout(
          session: WorkoutSession(
            id: 1,
            name: 'Calisthenics A',
            startedAt: DateTime(2026, 3, 2, 10, 0),
            completedAt: sessionDate,
            notes: '',
          ),
          exercises: const [
            SessionExercise(
              id: 10,
              sessionId: 1,
              exerciseId: 1,
              name: 'Wall Push-ups',
              category: 'Calisthenics',
              equipment: 'Wall',
              notes: '',
              position: 0,
            ),
            SessionExercise(
              id: 11,
              sessionId: 1,
              exerciseId: 2,
              name: 'Incline Push-ups',
              category: 'Calisthenics',
              equipment: 'Bench',
              notes: '',
              position: 1,
            ),
          ],
          sets: const [
            // Wall Push-ups: 3 sets of 10
            SessionSet(
              id: 101,
              sessionExerciseId: 10,
              position: 0,
              reps: 10,
              isCompleted: true,
            ),
            SessionSet(
              id: 102,
              sessionExerciseId: 10,
              position: 1,
              reps: 12,
              isCompleted: true,
            ),
            SessionSet(
              id: 103,
              sessionExerciseId: 10,
              position: 2,
              reps: 10,
              isCompleted: true,
            ),
            // Incline Push-ups: 3 sets of 10
            SessionSet(
              id: 104,
              sessionExerciseId: 11,
              position: 0,
              reps: 10,
              isCompleted: true,
            ),
            SessionSet(
              id: 105,
              sessionExerciseId: 11,
              position: 1,
              reps: 10,
              isCompleted: true,
            ),
            SessionSet(
              id: 106,
              sessionExerciseId: 11,
              position: 2,
              reps: 10,
              isCompleted: true,
            ),
          ],
        );

        final archive = TrainingArchive([workout]);
        final pushUps = evaluateCategoryProgression(
          pushUpProgressionDef,
          archive,
        );

        expect(pushUps.sections[0].isCompleted, isTrue);
        expect(pushUps.sections[1].isUnlocked, isTrue); // UNLOCKED!
        expect(pushUps.sections[1].isCompleted, isFalse);
        expect(pushUps.sections[2].isUnlocked, isFalse); // Stays locked
        expect(pushUps.sections[3].isUnlocked, isFalse); // Stays locked

        expect(pushUps.sections[0].exercises[0].lastPracticed, sessionDate);
        expect(
          pushUps.sections[0].exercises[0].bestPerformance,
          contains('12 reps'),
        );
      },
    );

    test('Pull-up Mastery Section 1 requires Dead Hang (30s) and Scapular Pull-ups (3x8)', () {
      final workout = CompletedWorkout(
        session: WorkoutSession(
          id: 2,
          name: 'Back & Grip',
          startedAt: DateTime(2026, 3, 3, 10, 0),
          completedAt: DateTime(2026, 3, 3, 11, 0),
          notes: '',
        ),
        exercises: const [
          SessionExercise(
            id: 20,
            sessionId: 2,
            exerciseId: 21,
            name: 'Dead Hang',
            category: 'Calisthenics',
            equipment: 'Pull-up bar',
            notes: '',
            position: 0,
          ),
          SessionExercise(
            id: 21,
            sessionId: 2,
            exerciseId: 22,
            name: 'Scapular Pull-up',
            category: 'Calisthenics',
            equipment: 'Pull-up bar',
            notes: '',
            position: 1,
          ),
        ],
        sets: const [
          // Dead hang: 35s hold
          SessionSet(
            id: 201,
            sessionExerciseId: 20,
            position: 0,
            holdSeconds: 35,
            isCompleted: true,
          ),
          // Scapular Pull-ups: 3 sets of 8
          SessionSet(
            id: 202,
            sessionExerciseId: 21,
            position: 0,
            reps: 8,
            isCompleted: true,
          ),
          SessionSet(
            id: 203,
            sessionExerciseId: 21,
            position: 1,
            reps: 8,
            isCompleted: true,
          ),
          SessionSet(
            id: 204,
            sessionExerciseId: 21,
            position: 2,
            reps: 10,
            isCompleted: true,
          ),
        ],
      );

      final archive = TrainingArchive([workout]);
      final pullUps = evaluateCategoryProgression(
        pullUpProgressionDef,
        archive,
      );

      expect(pullUps.sections[0].isCompleted, isTrue);
      expect(
        pullUps.sections[1].isUnlocked,
        isTrue,
      ); // Assisted Stage unlocked!
      expect(pullUps.sections[2].isUnlocked, isFalse);
    });
  });

  group('Progression UI Widgets', () {
    testWidgets(
      'Locked section displays lock icon, message, and does not open on tap',
      (tester) async {
        const sectionStatus = ProgressionSectionStatus(
          index: 1,
          def: ProgressionSectionDef(
            title: 'Section 2: Beginner 2',
            subtitle: 'Master negative and standard push-ups',
            exercises: [
              ProgressionExerciseDef(
                name: 'Negative Push-ups',
                targetDescription: '3 sets of 8 reps',
                aliases: [],
              ),
            ],
          ),
          exercises: [
            ProgressionExerciseStatus(
              def: ProgressionExerciseDef(
                name: 'Negative Push-ups',
                targetDescription: '3 sets of 8 reps',
                aliases: [],
              ),
              isCompleted: false,
              bestPerformance: 'None logged',
              lastPracticed: null,
            ),
          ],
          isUnlocked: false, // LOCKED
          isCompleted: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ForgeTheme.dark,
            home: const Scaffold(
              body: ProgressionSectionCard(section: sectionStatus),
            ),
          ),
        );

        expect(find.text('Section 2: Beginner 2'), findsOneWidget);
        expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
        expect(
          find.text('Complete the previous section to unlock this stage.'),
          findsOneWidget,
        );
        expect(
          find.text('Negative Push-ups'),
          findsNothing,
        ); // Collapsed and locked

        // Tap the locked section card
        await tester.tap(find.text('Section 2: Beginner 2'));
        await tester.pumpAndSettle();

        // Must NOT open or show exercises
        expect(find.text('Negative Push-ups'), findsNothing);
      },
    );

    testWidgets('Unlocked section opens and shows exercise requirements', (
      tester,
    ) async {
      const sectionStatus = ProgressionSectionStatus(
        index: 0,
        def: ProgressionSectionDef(
          title: 'Section 1: Beginner 1',
          subtitle: 'Build shoulder stability',
          exercises: [
            ProgressionExerciseDef(
              name: 'Wall Push-ups',
              targetDescription: '3 sets of 10 reps',
              aliases: [],
            ),
          ],
        ),
        exercises: [
          ProgressionExerciseStatus(
            def: ProgressionExerciseDef(
              name: 'Wall Push-ups',
              targetDescription: '3 sets of 10 reps',
              aliases: [],
            ),
            isCompleted: false,
            bestPerformance: 'None logged',
            lastPracticed: null,
          ),
        ],
        isUnlocked: true, // UNLOCKED
        isCompleted: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ForgeTheme.dark,
          home: const Scaffold(
            body: ProgressionSectionCard(section: sectionStatus),
          ),
        ),
      );

      expect(find.text('Section 1: Beginner 1'), findsOneWidget);
      expect(find.text('Wall Push-ups'), findsOneWidget);
      expect(find.text('3 sets of 10 reps'), findsOneWidget);
      expect(find.text('Best: None logged'), findsOneWidget);
      expect(find.text('Last: Never'), findsOneWidget);
      expect(find.text('INCOMPLETE'), findsOneWidget);
    });

    testWidgets(
      'PushUpMasteryScreen renders all 4 sections with Section 1 unlocked',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              trainingArchiveProvider.overrideWith(
                (ref) => Stream.value(const TrainingArchive([])),
              ),
            ],
            child: MaterialApp(
              theme: ForgeTheme.dark,
              home: const PushUpMasteryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Push-up Mastery'), findsOneWidget);
        expect(find.text('Section 1: Beginner 1'), findsOneWidget);
        expect(find.text('Section 2: Beginner 2'), findsOneWidget);
        expect(find.text('Section 3: Intermediate'), findsOneWidget);
        expect(find.text('Section 4: Advanced'), findsOneWidget);

        // Section 1 should be unlocked
        expect(find.text('Wall Push-ups'), findsOneWidget);
        expect(find.text('Incline Push-ups'), findsOneWidget);

        // Later sections should display lock message
        expect(
          find.text('Complete the previous section to unlock this stage.'),
          findsNWidgets(3),
        );
      },
    );

    testWidgets(
      'PullUpMasteryScreen renders all 4 sections with Section 1 unlocked',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              trainingArchiveProvider.overrideWith(
                (ref) => Stream.value(const TrainingArchive([])),
              ),
            ],
            child: MaterialApp(
              theme: ForgeTheme.dark,
              home: const PullUpMasteryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pull-up Mastery'), findsOneWidget);
        expect(find.text('Section 1: Foundation'), findsOneWidget);
        expect(find.text('Section 2: Assisted Stage'), findsOneWidget);
        expect(find.text('Section 3: Strict Stage'), findsOneWidget);
        expect(find.text('Section 4: Advanced'), findsOneWidget);

        // Section 1 should be unlocked
        expect(find.text('Dead Hang'), findsOneWidget);
        expect(find.text('Scapular Pull-ups'), findsOneWidget);

        // Later sections should display lock message
        expect(
          find.text('Complete the previous section to unlock this stage.'),
          findsNWidgets(3),
        );
      },
    );
  });
}
