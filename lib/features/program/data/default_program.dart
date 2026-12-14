class ExerciseSeed {
  const ExerciseSeed(
    this.name,
    this.muscles,
    this.equipment, {
    this.type = 'Strength',
    this.instructions = '',
  });
  final String name, muscles, equipment, type, instructions;
}

const exerciseTypes = ['Strength', 'Calisthenics', 'Skill', 'Cardio'];
const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const defaultExercises = [
  ExerciseSeed('Barbell Bench Press', 'Chest, Triceps', 'Barbell'),
  ExerciseSeed('Incline Dumbbell Press', 'Chest, Shoulders', 'Dumbbells'),
  ExerciseSeed('Overhead Press', 'Shoulders, Triceps', 'Barbell'),
  ExerciseSeed('Lateral Raise', 'Shoulders', 'Dumbbells'),
  ExerciseSeed('Triceps Pushdown', 'Triceps', 'Cable'),
  ExerciseSeed('Overhead Cable Triceps Extension', 'Triceps', 'Cable'),
  ExerciseSeed(
    'Push-up',
    'Chest, Triceps, Core',
    'Bodyweight',
    type: 'Calisthenics',
  ),
  ExerciseSeed('Pull-up', 'Back, Biceps', 'Pull-up bar', type: 'Calisthenics'),
  ExerciseSeed('Dip', 'Chest, Triceps', 'Parallel bars', type: 'Calisthenics'),
  ExerciseSeed('Barbell Row', 'Back, Biceps', 'Barbell'),
  ExerciseSeed('Lat Pulldown', 'Back, Biceps', 'Cable'),
  ExerciseSeed('Face Pull', 'Rear shoulders, Upper back', 'Cable'),
  ExerciseSeed('Dumbbell Rear Delt Fly', 'Rear shoulders, Upper back', 'Dumbbells'),
  ExerciseSeed('Dumbbell Curl', 'Biceps', 'Dumbbells'),
  ExerciseSeed('Inverted Row', 'Back, Biceps', 'Low bar', type: 'Calisthenics'),
  ExerciseSeed(
    'Scapular Pull-up',
    'Back, Shoulders',
    'Pull-up bar',
    type: 'Calisthenics',
  ),
  ExerciseSeed('Back Squat', 'Quadriceps, Glutes', 'Barbell'),
  ExerciseSeed('Romanian Deadlift', 'Hamstrings, Glutes', 'Barbell'),
  ExerciseSeed('Walking Lunge', 'Quadriceps, Glutes', 'Dumbbells'),
  ExerciseSeed('Standing Calf Raise', 'Calves', 'Bodyweight'),
  ExerciseSeed(
    'Hanging Leg Raise',
    'Abs, Hip flexors',
    'Pull-up bar',
    type: 'Calisthenics',
  ),
  ExerciseSeed(
    'Hanging Knee Raise',
    'Abs, Hip flexors',
    'Pull-up bar',
    type: 'Calisthenics',
  ),
  ExerciseSeed(
    'Cable Crunch',
    'Abs, Core',
    'Cable',
    type: 'Strength',
  ),
  ExerciseSeed(
    'Reverse Crunch',
    'Abs, Lower abs',
    'Bodyweight',
    type: 'Calisthenics',
  ),
  ExerciseSeed(
    'Kneeling Ab Wheel Rollout',
    'Abs, Core',
    'Ab wheel',
    type: 'Calisthenics',
  ),
  ExerciseSeed(
    'Planche Lean',
    'Shoulders, Core',
    'Bodyweight',
    type: 'Skill',
    instructions:
        'Protract shoulder blades with locked elbows. Enter hold seconds manually.',
  ),
  ExerciseSeed(
    'Muscle-up Transition',
    'Back, Triceps, Core',
    'Pull-up bar',
    type: 'Skill',
    instructions: 'Controlled false-grip or low-bar transition drill.',
  ),
  ExerciseSeed(
    'Dead Bug',
    'Core, Stability',
    'Bodyweight',
    type: 'Calisthenics',
    instructions: 'Keep lower back pressed into the floor throughout each rep.',
  ),
  ExerciseSeed(
    'Side Plank',
    'Obliques, Core',
    'Bodyweight',
    type: 'Calisthenics',
    instructions: 'Enter achieved hold seconds per side manually.',
  ),
  ExerciseSeed(
    'Plank',
    'Core',
    'Bodyweight',
    type: 'Calisthenics',
    instructions:
        'Hold with a steady body position. Enter a hold target manually.',
  ),
  ExerciseSeed('Seated Cable Row', 'Back, Biceps', 'Cable'),
  ExerciseSeed('Dumbbell Shoulder Press', 'Shoulders, Triceps', 'Dumbbells'),
  ExerciseSeed(
    'L-sit',
    'Core, Hip flexors, Triceps',
    'Parallettes',
    type: 'Skill',
    instructions:
        'Use a tuck or one-leg variation when needed. Enter hold seconds manually.',
  ),
  ExerciseSeed(
    'Handstand',
    'Shoulders, Core',
    'Bodyweight',
    type: 'Skill',
    instructions:
        'Choose a wall-supported or free-standing variation. Enter hold seconds manually.',
  ),
  ExerciseSeed('Hollow Body Hold', 'Core', 'Bodyweight', type: 'Calisthenics'),
  ExerciseSeed(
    'Brisk Walk',
    'Full body',
    'None',
    type: 'Cardio',
    instructions: 'Choose a comfortable distance or effort. No timer is used.',
  ),
  ExerciseSeed(
    'Incline Push-up',
    'Chest, Triceps',
    'Bench',
    type: 'Calisthenics',
  ),
  ExerciseSeed(
    'Assisted Pull-up',
    'Back, Biceps',
    'Assisted machine',
    type: 'Calisthenics',
  ),
  ExerciseSeed(
    'Assisted Dip',
    'Chest, Triceps',
    'Assisted machine',
    type: 'Calisthenics',
  ),
  ExerciseSeed('Tuck L-sit', 'Core, Hip flexors', 'Parallettes', type: 'Skill'),
  ExerciseSeed('Wall Handstand', 'Shoulders, Core', 'Wall', type: 'Skill'),
];

typedef ExercisePrescription = ({
  String name,
  int sets,
  int? min,
  int? max,
  int? hold,
});
ExercisePrescription _reps(String name, int sets, int min, int max) =>
    (name: name, sets: sets, min: min, max: max, hold: null);
ExercisePrescription _hold(String name, int sets, int seconds) =>
    (name: name, sets: sets, min: null, max: null, hold: seconds);

class DayScheduleMetadata {
  const DayScheduleMetadata({
    required this.weekday,
    required this.workoutTitle,
    required this.location,
    this.trackId,
    this.coreSessionLabel,
    this.isRestDay = false,
    this.isTechniqueSession = false,
  });

  final int weekday;
  final String workoutTitle;
  final String location;
  final String? trackId;
  final String? coreSessionLabel;
  final bool isRestDay;
  final bool isTechniqueSession;
}

const forgeWeeklyDayMetadata = <int, DayScheduleMetadata>{
  1: DayScheduleMetadata(
    weekday: 1,
    workoutTitle: 'Gym Legs + ABS Strength',
    location: 'Gym',
    trackId: 'gym_legs',
    coreSessionLabel: 'ABS Strength: Cable Crunch • Reverse Crunch • Ab Wheel',
  ),
  2: DayScheduleMetadata(
    weekday: 2,
    workoutTitle: 'Home Push-ups + Planche + Handstand',
    location: 'Home',
    trackId: 'home_pushups',
  ),
  3: DayScheduleMetadata(
    weekday: 3,
    workoutTitle: 'Home Pull-ups + Muscle-up + Hanging Core',
    location: 'Home',
    trackId: 'home_pullups',
    coreSessionLabel: 'Hanging Core: Hanging Knee/Leg Raises • Hollow Body Hold',
  ),
  4: DayScheduleMetadata(
    weekday: 4,
    workoutTitle: 'Rest & Recovery',
    location: 'Rest',
    isRestDay: true,
  ),
  5: DayScheduleMetadata(
    weekday: 5,
    workoutTitle: 'Light Calisthenics Technique + Core Stability',
    location: 'Home',
    coreSessionLabel: 'Light Core Stability: Tuck L-sit • Dead Bug • Side Plank',
    isTechniqueSession: true,
  ),
  6: DayScheduleMetadata(
    weekday: 6,
    workoutTitle: 'Gym Push — Chest, Shoulders, Triceps',
    location: 'Gym',
    trackId: 'gym_push',
  ),
  7: DayScheduleMetadata(
    weekday: 7,
    workoutTitle: 'Gym Pull — Back, Biceps',
    location: 'Gym',
    trackId: 'gym_pull',
  ),
};

/// Resolves the mastery track ID associated with a template (from its notes or name).
String? trackIdForTemplate(String name, String notes) {
  final match = RegExp(r'Track:\s*([a-z_]+)').firstMatch(notes);
  if (match != null) return match.group(1);
  final lower = name.toLowerCase();
  if (lower.contains('gym legs')) return 'gym_legs';
  if (lower.contains('home push-ups') || lower.contains('home pushups')) {
    return 'home_pushups';
  }
  if (lower.contains('home pull-ups') || lower.contains('home pullups')) {
    return 'home_pullups';
  }
  if (lower.contains('gym push')) return 'gym_push';
  if (lower.contains('gym pull')) return 'gym_pull';
  return null;
}

bool isTechniqueTemplate(String name, String notes) =>
    notes.contains('Mode: technique') ||
    name.toLowerCase().contains('light calisthenics technique');

String locationForTemplate(String name, String notes) {
  final trackId = trackIdForTemplate(name, notes);
  if (trackId != null) {
    return trackId.startsWith('gym_') ? 'Gym' : 'Home';
  }
  if (isTechniqueTemplate(name, notes)) return 'Home';
  final lower = name.toLowerCase();
  if (lower.contains('gym')) return 'Gym';
  if (lower.contains('home') || lower.contains('calisthenics')) return 'Home';
  return 'Custom';
}

const legacyDefaultTemplateNames = {
  'Push + Calisthenics',
  'Pull + Calisthenics',
  'Legs + Abs',
  'Upper Body Hypertrophy',
  'Calisthenics Skills + Cardio',
};

final defaultProgram =
    <
      ({
        String name,
        int day,
        String? trackId,
        String notes,
        List<ExercisePrescription> exercises,
      })
    >[
      (
        name: 'Gym Legs + ABS Strength',
        day: 1,
        trackId: 'gym_legs',
        notes:
            'Track: gym_legs | Location: Gym | ABS Strength: Cable Crunch, Reverse Crunch, Ab Wheel progression.',
        exercises: [
          _reps('Back Squat', 4, 6, 10),
          _reps('Romanian Deadlift', 3, 8, 12),
          _reps('Walking Lunge', 3, 10, 12),
          _reps('Standing Calf Raise', 4, 12, 20),
          _reps('Cable Crunch', 3, 10, 15),
          _reps('Reverse Crunch', 3, 10, 15),
          _reps('Kneeling Ab Wheel Rollout', 3, 6, 12),
        ],
      ),
      (
        name: 'Home Push-ups + Planche + Handstand',
        day: 2,
        trackId: 'home_pushups',
        notes:
            'Track: home_pushups | Location: Home | Push-up mastery + Planche & Handstand skill work.',
        exercises: [
          _reps('Push-up', 3, 8, 15),
          _reps('Incline Push-up', 3, 10, 15),
          _reps('Dip', 3, 6, 12),
          _hold('Planche Lean', 3, 15),
          _hold('Wall Handstand', 3, 20),
        ],
      ),
      (
        name: 'Home Pull-ups + Muscle-up + Hanging Core',
        day: 3,
        trackId: 'home_pullups',
        notes:
            'Track: home_pullups | Location: Home | Hanging Core: Hanging Knee/Leg Raises, Hollow Body Hold.',
        exercises: [
          _reps('Pull-up', 4, 4, 8),
          _reps('Scapular Pull-up', 3, 6, 10),
          _reps('Inverted Row', 3, 8, 12),
          _reps('Muscle-up Transition', 3, 4, 6),
          _reps('Hanging Knee Raise', 3, 8, 12),
          _reps('Hanging Leg Raise', 3, 6, 10),
          _hold('Hollow Body Hold', 3, 20),
        ],
      ),
      (
        name: 'Light Calisthenics Technique + Core Stability',
        day: 5,
        trackId: null,
        notes:
            'Mode: technique | Location: Home | Lightweight technique & Light Core Stability (Tuck L-sit, Dead Bug, Side Plank). Does not unlock mastery levels.',
        exercises: [
          _hold('Wall Handstand', 3, 20),
          _hold('Planche Lean', 3, 12),
          _reps('Scapular Pull-up', 2, 8, 10),
          _hold('Tuck L-sit', 3, 12),
          _reps('Dead Bug', 3, 10, 12),
          _hold('Side Plank', 2, 25),
        ],
      ),
      (
        name: 'Gym Push — Chest, Shoulders, Triceps',
        day: 6,
        trackId: 'gym_push',
        notes:
            'Track: gym_push | Location: Gym | Fixed Saturday Gym Push mastery session.',
        exercises: [
          _reps('Barbell Bench Press', 3, 6, 10),
          _reps('Incline Dumbbell Press', 3, 8, 12),
          _reps('Dumbbell Shoulder Press', 3, 8, 12),
          _reps('Overhead Press', 3, 6, 10),
          _reps('Lateral Raise', 3, 12, 15),
          _reps('Triceps Pushdown', 3, 10, 15),
          _reps('Dip', 3, 6, 10),
        ],
      ),
      (
        name: 'Gym Pull — Back, Biceps',
        day: 7,
        trackId: 'gym_pull',
        notes:
            'Track: gym_pull | Location: Gym | Fixed Sunday Gym Pull mastery session.',
        exercises: [
          _reps('Barbell Row', 3, 6, 10),
          _reps('Lat Pulldown', 3, 8, 12),
          _reps('Seated Cable Row', 3, 8, 12),
          _reps('Face Pull', 3, 12, 15),
          _reps('Dumbbell Curl', 3, 8, 12),
          _reps('Pull-up', 3, 4, 8),
        ],
      ),
    ];
