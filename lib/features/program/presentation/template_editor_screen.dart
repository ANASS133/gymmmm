import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/default_program.dart';
import '../data/program_providers.dart';
import '../data/program_repository.dart';
import 'program_actions.dart';
import 'program_dialogs.dart';

String setTargetLabel(TemplateSet set) {
  final targets = <String>[
    if (set.reps != null)
      '${set.reps}${set.repsMax != null && set.repsMax != set.reps ? '-${set.repsMax}' : ''} reps',
    if (set.weightKg != null) '${set.weightKg} kg',
    if (set.assistanceKg != null) '${set.assistanceKg} kg assistance',
    if (set.holdSeconds != null) '${set.holdSeconds}s hold (manual)',
  ];
  return targets.isEmpty ? 'Prescribed set' : targets.join(' / ');
}

class TemplateEditorScreen extends ConsumerWidget {
  const TemplateEditorScreen({super.key, required this.templateId});
  final int templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Workout template')),
    body: SafeArea(
      child: ref
          .watch(programProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Template unavailable',
              message: 'Reload your program to try again.',
              action: FilledButton(
                onPressed: () => ref.invalidate(programProvider),
                child: const Text('Retry'),
              ),
            ),
            data: (program) {
              final template = program.templates
                  .where((t) => t.id == templateId)
                  .firstOrNull;
              if (template == null) {
                return const EmptyState(
                  icon: Icons.fitness_center,
                  title: 'Template no longer exists',
                  message: 'Return to your program to choose another workout.',
                );
              }
              final entries = program.entriesFor(templateId);
              final repo = ref.read(programRepositoryProvider);
              final isMastery =
                  trackIdForTemplate(template.name, template.notes) != null;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        template.name,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (template.notes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(template.notes),
                      ],
                      if (!isMastery) ...[
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                editTemplate(context, repo, template: template),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Name & notes'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Assigned days',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var day = 1; day <= 7; day++)
                            FilterChip(
                              label: Text(weekdays[day - 1].substring(0, 3)),
                              selected:
                                  program.templateForDay(day)?.id == templateId,
                              onSelected: (selected) async {
                                await programAction(
                                  context,
                                  () => repo.assignDay(
                                    day,
                                    selected ? templateId : null,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Exercises / ${entries.length}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isMastery
                            ? 'Prescribed exercises and sets for this workout.'
                            : 'Tap any set to adjust its target values.',
                      ),
                      const SizedBox(height: 20),
                      for (var index = 0; index < entries.length; index++)
                        _ExerciseCard(
                          key: ValueKey(entries[index].id),
                          entry: entries[index],
                          program: program,
                          isMastery: isMastery,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
    ),
  );
}

class _ExerciseCard extends ConsumerWidget {
  const _ExerciseCard({
    super.key,
    required this.entry,
    required this.program,
    required this.isMastery,
  });
  final TemplateExercise entry;
  final ProgramSnapshot program;
  final bool isMastery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercise = program.exerciseFor(entry.exerciseId);
    final sets = program.setsFor(entry.id);
    final repo = ref.read(programRepositoryProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${exercise.muscleGroups} / ${exercise.equipment}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Divider(height: 24),
              for (var index = 0; index < sets.length; index++)
                ListTile(
                  key: ValueKey(sets[index].id),
                  contentPadding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(
                    setTargetLabel(sets[index]),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  onTap: isMastery
                      ? null
                      : () =>
                            editSet(context, repo, entry.id, set: sets[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
