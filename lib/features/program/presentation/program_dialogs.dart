import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../data/default_program.dart';
import '../data/program_repository.dart';
import 'program_actions.dart';

Future<int?> editTemplate(
  BuildContext context,
  ProgramRepository repository, {
  WorkoutTemplate? template,
}) => showDialog<int>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _EditDialog(
    repository: repository,
    template: template,
    kind: _Kind.template,
  ),
);

Future<int?> editExercise(
  BuildContext context,
  ProgramRepository repository, {
  Exercise? exercise,
}) => showDialog<int>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _EditDialog(
    repository: repository,
    exercise: exercise,
    kind: _Kind.exercise,
  ),
);

Future<int?> editSet(
  BuildContext context,
  ProgramRepository repository,
  int entryId, {
  TemplateSet? set,
}) => showDialog<int>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _EditDialog(
    repository: repository,
    entryId: entryId,
    set: set,
    kind: _Kind.set,
  ),
);

enum _Kind { template, exercise, set }

class _EditDialog extends StatefulWidget {
  const _EditDialog({
    required this.repository,
    required this.kind,
    this.template,
    this.exercise,
    this.entryId,
    this.set,
  });
  final ProgramRepository repository;
  final _Kind kind;
  final WorkoutTemplate? template;
  final Exercise? exercise;
  final int? entryId;
  final TemplateSet? set;
  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{};
  late String _type;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final exercise = widget.exercise;
    final set = widget.set;
    _type =
        exerciseTypes
            .where((t) => t.toLowerCase() == exercise?.category.toLowerCase())
            .firstOrNull ??
        'Strength';
    final values = <String, Object?>{
      'Name': widget.kind == _Kind.template
          ? widget.template?.name
          : exercise?.name,
      'Notes': widget.template?.notes,
      'Muscle groups': exercise?.muscleGroups,
      'Equipment': exercise?.equipment,
      'Instructions': exercise?.instructions,
      'Minimum reps': set?.reps,
      'Maximum reps': set?.repsMax,
      'Weight (kg)': set?.weightKg,
      'Assistance (kg)': set?.assistanceKg,
      'Hold (seconds, manual)': set?.holdSeconds,
    };
    for (final entry in values.entries) {
      _fields[entry.key] = TextEditingController(
        text: entry.value?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String value(String label) => _fields[label]!.text.trim();

  Widget field(
    String label, {
    bool required = false,
    bool numeric = false,
    bool decimal = false,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: _fields[label],
      enabled: !_saving,
      maxLines: lines,
      maxLength: numeric ? 9 : (lines > 1 ? 2000 : 120),
      keyboardType: numeric
          ? TextInputType.numberWithOptions(decimal: decimal)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        helperText: numeric ? 'Optional' : null,
      ),
      validator: (raw) {
        final text = raw?.trim() ?? '';
        if (required && text.isEmpty) return 'Required';
        if (numeric && text.isNotEmpty) {
          final number = decimal ? double.tryParse(text) : int.tryParse(text);
          if (number == null || !number.isFinite || number < 0) {
            return 'Enter a nonnegative ${decimal ? 'number' : 'whole number'}';
          }
        }
        return null;
      },
    ),
  );

  Future<void> save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = widget.repository;
      int result;
      switch (widget.kind) {
        case _Kind.template:
          result = await repo.saveTemplate(
            id: widget.template?.id,
            name: value('Name'),
            notes: value('Notes'),
          );
        case _Kind.exercise:
          result = await repo.saveExercise(
            id: widget.exercise?.id,
            name: value('Name'),
            muscles: value('Muscle groups'),
            equipment: value('Equipment'),
            type: _type,
            instructions: value('Instructions'),
          );
        case _Kind.set:
          await repo.saveSet(
            id: widget.set?.id,
            entryId: widget.entryId!,
            reps: int.tryParse(value('Minimum reps')),
            repsMax: int.tryParse(value('Maximum reps')),
            weightKg: double.tryParse(value('Weight (kg)')),
            assistanceKg: double.tryParse(value('Assistance (kg)')),
            holdSeconds: int.tryParse(value('Hold (seconds, manual)')),
          );
          result = widget.set?.id ?? 0;
      }
      if (mounted) Navigator.pop(context, result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing =
        widget.template != null ||
        widget.exercise != null ||
        widget.set != null;
    final title = switch (widget.kind) {
      _Kind.template => 'template',
      _Kind.exercise => 'exercise',
      _Kind.set => 'set target',
    };
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text('${editing ? 'Edit' : 'New'} $title'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.kind != _Kind.set) field('Name', required: true),
                  if (widget.kind == _Kind.template) field('Notes', lines: 3),
                  if (widget.kind == _Kind.exercise) ...[
                    field('Muscle groups', required: true),
                    field('Equipment', required: true),
                    DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Exercise type',
                      ),
                      items: [
                        for (final type in exerciseTypes)
                          DropdownMenuItem(value: type, child: Text(type)),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _type = value!),
                    ),
                    const SizedBox(height: 16),
                    field('Instructions', lines: 3),
                  ],
                  if (widget.kind == _Kind.set) ...[
                    const Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: Text(
                        'Set a rep range, load, assistance, or manually entered hold target. Leave unused fields blank.',
                      ),
                    ),
                    field('Minimum reps', numeric: true),
                    field('Maximum reps', numeric: true),
                    field('Weight (kg)', numeric: true, decimal: true),
                    field('Assistance (kg)', numeric: true, decimal: true),
                    field('Hold (seconds, manual)', numeric: true),
                  ],
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _saving ? null : save,
            child: Text(_saving ? 'Saving...' : 'Save'),
          ),
        ],
      ),
    );
  }
}
