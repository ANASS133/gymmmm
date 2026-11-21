import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../program/presentation/program_actions.dart';
import '../../workout/data/workout_exercise_rules.dart';
import '../../workout/data/workout_repository.dart';
import '../../workout/presentation/workout_set_row.dart';
import '../data/history_providers.dart';
import '../data/training_archive.dart';

class SessionEditorScreen extends ConsumerStatefulWidget {
  const SessionEditorScreen({super.key, required this.original});
  final CompletedWorkout original;
  @override
  ConsumerState<SessionEditorScreen> createState() =>
      _SessionEditorScreenState();
}

class _SessionEditorScreenState extends ConsumerState<SessionEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _notes;
  late List<SessionSet> _sets;
  late DateTime _date;
  final _invalid = <String>{};
  bool _dirty = false, _saving = false, _allowPop = false, _asking = false;
  int _nextId = -1;

  bool get _isMastery => isMasterySession(
    widget.original.session,
    widget.original.exercises,
  );

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.original.session.name);
    _notes = TextEditingController(text: widget.original.session.notes);
    _sets = [...widget.original.sets];
    _date = widget.original.session.completedAt!;
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_asking || _saving) return;
    _asking = true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard these edits?'),
        content: const Text(
          'Your saved session will stay as it was before editing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard edits'),
          ),
        ],
      ),
    );
    _asking = false;
    if (leave == true && mounted) {
      setState(() => _allowPop = true);
      Navigator.pop(context);
    }
  }

  Future<void> _pickDate() async {
    final chosen = await showDatePicker(
      context: context,
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      initialDate: _date.toLocal(),
    );
    if (chosen == null || !mounted) return;
    final old = _date.toLocal();
    final candidate = DateTime(
      chosen.year,
      chosen.month,
      chosen.day,
      old.hour,
      old.minute,
      old.second,
    );
    setState(() {
      _date = candidate.isAfter(DateTime.now()) ? DateTime.now() : candidate;
      _dirty = true;
    });
  }

  void _edit(SessionSet set, SetField field, num? value, String? error) {
    final key = '${set.id}/${field.name}';
    setState(() {
      _dirty = true;
      if (error != null) {
        _invalid.add(key);
        return;
      }
      _invalid.remove(key);
      set = _sets.firstWhere((s) => s.id == set.id);
      final exercise = widget.original.exercises.firstWhere(
        (e) => e.id == set.sessionExerciseId,
      );
      final draft = switch (field) {
        SetField.reps => set.copyWith(reps: Value(value as int?)),
        SetField.weightKg => set.copyWith(weightKg: Value(value?.toDouble())),
        SetField.assistanceKg => set.copyWith(
          assistanceKg: Value(value?.toDouble()),
        ),
        SetField.holdSeconds => set.copyWith(holdSeconds: Value(value as int?)),
      };
      final updated = draft.copyWith(
        isCompleted: hasRequiredSetInputs(exercise, draft),
      );
      _sets[_sets.indexWhere((s) => s.id == set.id)] = updated;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _invalid.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correct invalid values before saving.')),
      );
      return;
    }
    setState(() => _saving = true);
    final saved = await programAction(
      context,
      () => ref
          .read(historyRepositoryProvider)
          .save(
            original: widget.original,
            name: _name.text,
            notes: _notes.text,
            completedAt: _date,
            sets: _sets,
          ),
    );
    if (!mounted) return;
    if (saved) {
      setState(() => _allowPop = true);
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving && (!_dirty || _allowPop),
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _leave();
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Edit completed session')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check),
            label: Text(_saving ? 'Saving...' : 'Save changes'),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Changes apply only to this completed session. Editing a set marks it incomplete; complete it again before saving.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    enabled: !_saving,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Session name',
                    ),
                    onChanged: (_) => setState(() => _dirty = true),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a session name'
                        : null,
                  ),
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(trainingDateLabel(_date)),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notes,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 5,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Session notes',
                    ),
                    onChanged: (_) => setState(() => _dirty = true),
                  ),
                  const SizedBox(height: 20),
                  for (final exercise in widget.original.exercises) ...[
                    Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('${exercise.equipment} / ${exercise.category}'),
                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        final sets =
                            _sets
                                .where(
                                  (s) => s.sessionExerciseId == exercise.id,
                                )
                                .toList()
                              ..sort(
                                (a, b) => a.position.compareTo(b.position),
                              );
                        return ReorderableListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          buildDefaultDragHandles: false,
                          itemCount: sets.length,
                          onReorderItem: (from, to) {
                            if (_saving || _isMastery) return;
                            final moved = [...sets];
                            moved.insert(to, moved.removeAt(from));
                            setState(() {
                              _dirty = true;
                              for (var i = 0; i < moved.length; i++) {
                                _sets[_sets.indexWhere(
                                  (s) => s.id == moved[i].id,
                                )] = moved[i].copyWith(
                                  position: i,
                                );
                              }
                            });
                          },
                          itemBuilder: (context, index) {
                            final set = sets[index];
                            return WorkoutSetRow(
                              key: ValueKey(set.id),
                              set: set,
                              exercise: exercise,
                              index: index,
                              enabled: !_saving,
                              isStructureLocked: _isMastery,
                              canComplete: !_invalid.any(
                                (key) => key.startsWith('${set.id}/'),
                              ),
                              onChange: (field, value, error) =>
                                  _edit(set, field, value, error),
                              onComplete: () {
                                try {
                                  final current = _sets.firstWhere(
                                    (s) => s.id == set.id,
                                  );
                                  if (!current.isCompleted) {
                                    validateCompletedSet(exercise, current);
                                  }
                                  setState(() {
                                    _dirty = true;
                                    _sets[_sets.indexWhere(
                                      (s) => s.id == set.id,
                                    )] = current.copyWith(
                                      isCompleted: !current.isCompleted,
                                    );
                                  });
                                } catch (error) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(errorMessage(error)),
                                    ),
                                  );
                                }
                              },
                              onDelete: () {
                                if (_isMastery) return;
                                setState(() {
                                  _dirty = true;
                                  _sets.removeWhere((s) => s.id == set.id);
                                  _invalid.removeWhere(
                                    (key) => key.startsWith('${set.id}/'),
                                  );
                                });
                              },
                            );
                          },
                        );
                      },
                    ),
                    if (!_isMastery)
                      TextButton.icon(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                final positions = _sets
                                    .where(
                                      (s) => s.sessionExerciseId == exercise.id,
                                    )
                                    .map((s) => s.position);
                                final position =
                                    positions.fold(
                                      -1,
                                      (a, b) => a > b ? a : b,
                                    ) +
                                    1;
                                _sets.add(
                                  SessionSet(
                                    id: _nextId--,
                                    sessionExerciseId: exercise.id,
                                    position: position,
                                    isCompleted: false,
                                  ),
                                );
                                _dirty = true;
                              }),
                        icon: const Icon(Icons.add),
                        label: const Text('Add set'),
                      ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
