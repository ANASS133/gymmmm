import 'package:forge_fitness/core/database/app_database.dart';
import 'package:forge_fitness/features/program/data/program_repository.dart';

const libraryFixture = [
  Exercise(
    id: 1,
    name: 'Pull-up',
    category: 'Calisthenics',
    equipment: 'Pull-up bar',
    muscleGroups: 'Back, Biceps',
    instructions: '',
    isCustom: false,
  ),
  Exercise(
    id: 2,
    name: 'Handstand',
    category: 'Skill',
    equipment: 'Wall',
    muscleGroups: 'Shoulders, Core',
    instructions: 'Wall supported',
    isCustom: false,
  ),
  Exercise(
    id: 3,
    name: 'Custom Row',
    category: 'Strength',
    equipment: 'Dumbbells',
    muscleGroups: 'Back',
    instructions: '',
    isCustom: true,
  ),
];

const programFixture = ProgramSnapshot(
  templates: [
    WorkoutTemplate(id: 1, name: 'Pull + Calisthenics', notes: '', position: 0),
  ],
  days: [ScheduleDay(weekday: 2, templateId: 1)],
  entries: [TemplateExercise(id: 1, templateId: 1, exerciseId: 1, position: 0)],
  sets: [
    TemplateSet(id: 1, templateExerciseId: 1, position: 0, reps: 4, repsMax: 8),
  ],
  exercises: libraryFixture,
);
