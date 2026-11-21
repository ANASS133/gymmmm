import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/default_program.dart';
import '../data/program_providers.dart';
import 'program_actions.dart';
import 'program_dialogs.dart';

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key, this.picker = false});
  final bool picker;
  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final _search = TextEditingController();
  String _query = '', _type = 'All types', _equipment = 'All equipment';
  bool _customOnly = false;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final id = await editExercise(context, ref.read(programRepositoryProvider));
    if (id != null && mounted && widget.picker) Navigator.pop(context, id);
  }

  void _details(Exercise exercise) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              exercise.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              '${exercise.muscleGroups}\n${exercise.equipment} / ${exercise.category}',
              style: const TextStyle(height: 1.7),
            ),
            if (exercise.instructions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(exercise.instructions),
            ],
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit exercise'),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    editExercise(
                      context,
                      ref.read(programRepositoryProvider),
                      exercise: exercise,
                    );
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete exercise'),
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    if (await confirmDelete(
                      context,
                      'Delete ${exercise.name}?',
                      'Exercises used in templates must be removed from those templates first. Historical performance is preserved.',
                    )) {
                      if (!mounted) return;
                      await programAction(
                        context,
                        () => ref
                            .read(programRepositoryProvider)
                            .deleteExercise(exercise.id),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(exerciseLibraryProvider);
    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.picker ? 'Choose an exercise' : 'Exercise library',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Create custom exercise',
                    onPressed: _create,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Search name, muscle, or equipment',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (value) =>
                    setState(() => _query = value.toLowerCase().trim()),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    DropdownButton<String>(
                      value: _type,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final type in ['All types', ...exerciseTypes])
                          DropdownMenuItem(value: type, child: Text(type)),
                      ],
                      onChanged: (value) => setState(() => _type = value!),
                    ),
                    const SizedBox(width: 20),
                    library.maybeWhen(
                      data: (items) {
                        final equipment =
                            items.map((e) => e.equipment).toSet().toList()
                              ..sort();
                        return DropdownButton<String>(
                          value: equipment.contains(_equipment)
                              ? _equipment
                              : 'All equipment',
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final item in ['All equipment', ...equipment])
                              DropdownMenuItem(value: item, child: Text(item)),
                          ],
                          onChanged: (value) =>
                              setState(() => _equipment = value!),
                        );
                      },
                      orElse: () => const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 16),
                    FilterChip(
                      label: const Text('Custom only'),
                      selected: _customOnly,
                      onSelected: (value) =>
                          setState(() => _customOnly = value),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: library.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => EmptyState(
              icon: Icons.search_off,
              title: 'Library unavailable',
              message: 'Try loading your exercises again.',
              action: FilledButton(
                onPressed: () => ref.invalidate(exerciseLibraryProvider),
                child: const Text('Retry'),
              ),
            ),
            data: (items) {
              final equipment = items.any((e) => e.equipment == _equipment)
                  ? _equipment
                  : 'All equipment';
              final filtered = items
                  .where(
                    (e) =>
                        (!_customOnly || e.isCustom) &&
                        (_type == 'All types' ||
                            e.category.toLowerCase() == _type.toLowerCase()) &&
                        (equipment == 'All equipment' ||
                            e.equipment == equipment) &&
                        '${e.name} ${e.muscleGroups} ${e.equipment} ${e.category}'
                            .toLowerCase()
                            .contains(_query),
                  )
                  .toList();
              if (filtered.isEmpty) {
                return EmptyState(
                  icon: Icons.search_off,
                  title: 'No exercises found',
                  message: 'Try a different search or add a custom exercise.',
                  action: TextButton(
                    onPressed: () {
                      _search.clear();
                      setState(() {
                        _query = '';
                        _type = 'All types';
                        _equipment = 'All equipment';
                        _customOnly = false;
                      });
                    },
                    child: const Text('Clear filters'),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final exercise = filtered[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Icon(
                        exercise.category == 'Skill'
                            ? Icons.accessibility_new
                            : Icons.fitness_center,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(exercise.name),
                      subtitle: Text(
                        '${exercise.muscleGroups}\n${exercise.equipment} / ${exercise.category}${exercise.isCustom ? ' / Custom' : ''}',
                      ),
                      isThreeLine: true,
                      onTap: () => widget.picker
                          ? Navigator.pop(context, exercise.id)
                          : _details(exercise),
                      trailing: IconButton(
                        tooltip: 'Exercise details',
                        onPressed: () => _details(exercise),
                        icon: const Icon(Icons.more_horiz),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
    return widget.picker
        ? Scaffold(
            appBar: AppBar(title: const Text('Exercise library')),
            body: SafeArea(child: body),
          )
        : body;
  }
}
