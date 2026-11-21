import 'package:material_ui/material_ui.dart';

import '../data/exercise_analytics.dart';

Future<String?> selectAnalyticsExercise(
  BuildContext context,
  List<AnalyticsExercise> exercises,
) => showDialog<String>(
  context: context,
  builder: (_) => _ExerciseSelector(exercises: exercises),
);

class _ExerciseSelector extends StatefulWidget {
  const _ExerciseSelector({required this.exercises});
  final List<AnalyticsExercise> exercises;
  @override
  State<_ExerciseSelector> createState() => _ExerciseSelectorState();
}

class _ExerciseSelectorState extends State<_ExerciseSelector> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final filtered = widget.exercises.where((e) => e.matches(_query)).toList();
    return Dialog(
      child: SizedBox(
        width: 460,
        height: 480,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select exercise',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close selector',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Search exercise history',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No matching exercises.'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final exercise = filtered[index];
                          return ListTile(
                            title: Text(exercise.name),
                            subtitle: Text(
                              '${exercise.equipment} / ${exercise.category}',
                            ),
                            onTap: () => Navigator.pop(context, exercise.key),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
