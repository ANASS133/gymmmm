import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/forge_theme.dart';
import '../data/gym_weight_progression.dart';
import '../data/level_models.dart';
import '../data/level_providers.dart';

/// Opens a modal sheet to configure or edit exercise-specific starting weights
/// (baselines) and equipment increment rules. Returns `true` if baselines were saved.
Future<bool> showBaselineSetupSheet(
  BuildContext context, {
  required List<ExerciseTargetDefinition> exercises,
  required Map<String, ExerciseBaseline> existingBaselines,
  required String title,
  String? subtitle,
  bool requireAll = false,
  bool initiallyShowEquipmentRules = false,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ForgeTheme.panelColor(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) => _BaselineSetupSheet(
      exercises: exercises,
      existingBaselines: existingBaselines,
      title: title,
      subtitle: subtitle,
      requireAll: requireAll,
      initiallyShowEquipmentRules: initiallyShowEquipmentRules,
    ),
  );
  return saved == true;
}

class _BaselineDraft {
  _BaselineDraft({
    required this.exercise,
    required this.loadType,
    required ExerciseBaseline? existing,
    this.showEquipmentRules = false,
  }) : weightController = TextEditingController(
         text: existing != null
             ? GymWeightProgression.formatKg(existing.workingWeightKg)
             : '',
       ),
       setsController = TextEditingController(
         text: (existing?.referenceSets ?? exercise.sets).toString(),
       ),
       repsController = TextEditingController(
         text: (existing?.referenceReps ?? exercise.targetReps ?? 8).toString(),
       ),
       barWeightController = TextEditingController(
         text: GymWeightProgression.formatKg(
           existing?.barWeightKg ?? GymWeightProgression.defaultBarWeightKg,
         ),
       ),
       platesController = TextEditingController(
         text:
             existing?.availablePlatesCsv ??
             GymWeightProgression.formatWeightListCsv(
               GymWeightProgression.defaultBarbellPlatesKg,
             ),
       ),
       dumbbellsController = TextEditingController(
         text: GymWeightProgression.formatWeightListCsv(
           GymWeightProgression.effectiveDumbbellsForBaseline(
                 existing?.availableDumbbellsCsv,
               ) ??
               GymWeightProgression.defaultDumbbellWeightsKg,
         ),
       ),
       incrementController = TextEditingController(
         text: GymWeightProgression.formatKg(
           existing?.machineIncrementKg ??
               GymWeightProgression.defaultMachineIncrementKg,
         ),
       );

  final ExerciseTargetDefinition exercise;
  final String loadType;
  final TextEditingController weightController;
  final TextEditingController setsController;
  final TextEditingController repsController;
  final TextEditingController barWeightController;
  final TextEditingController platesController;
  final TextEditingController dumbbellsController;
  final TextEditingController incrementController;
  bool showEquipmentRules;
  String? errorText;

  void dispose() {
    weightController.dispose();
    setsController.dispose();
    repsController.dispose();
    barWeightController.dispose();
    platesController.dispose();
    dumbbellsController.dispose();
    incrementController.dispose();
  }
}

class _BaselineSetupSheet extends ConsumerStatefulWidget {
  const _BaselineSetupSheet({
    required this.exercises,
    required this.existingBaselines,
    required this.title,
    this.subtitle,
    required this.requireAll,
    this.initiallyShowEquipmentRules = false,
  });

  final List<ExerciseTargetDefinition> exercises;
  final Map<String, ExerciseBaseline> existingBaselines;
  final String title;
  final String? subtitle;
  final bool requireAll;
  final bool initiallyShowEquipmentRules;

  @override
  ConsumerState<_BaselineSetupSheet> createState() =>
      _BaselineSetupSheetState();
}

class _BaselineSetupSheetState extends ConsumerState<_BaselineSetupSheet> {
  late final List<_BaselineDraft> _drafts;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _drafts = [
      for (final ex in widget.exercises)
        _BaselineDraft(
          exercise: ex,
          loadType:
              widget.existingBaselines[ex.id]?.loadType ??
              GymWeightProgression.inferLoadType(ex),
          existing: widget.existingBaselines[ex.id],
          showEquipmentRules: widget.initiallyShowEquipmentRules,
        ),
    ];
  }

  @override
  void dispose() {
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    bool hasError = false;
    final parsedEntries =
        <
          ({
            _BaselineDraft draft,
            double weight,
            int sets,
            int reps,
            double? barWeight,
            String? platesCsv,
            String? dumbbellsCsv,
            double? increment,
          })
        >[];

    for (final d in _drafts) {
      d.errorText = null;
      final rawWeight = d.weightController.text.trim();
      if (rawWeight.isEmpty) {
        if (widget.requireAll) {
          d.errorText = 'Enter your working weight in kg';
          hasError = true;
        }
        continue;
      }
      final weight = double.tryParse(rawWeight);
      final isAssist = d.loadType == ExerciseLoadType.assistedMachine;
      if (weight == null ||
          !weight.isFinite ||
          (isAssist ? weight < 0 : weight <= 0)) {
        d.errorText = isAssist
            ? 'Enter a valid assistance >= 0 kg'
            : 'Enter a valid weight > 0 kg';
        hasError = true;
        continue;
      }

      final sets = int.tryParse(d.setsController.text.trim()) ?? d.exercise.sets;
      final reps =
          int.tryParse(d.repsController.text.trim()) ??
          d.exercise.targetReps ??
          8;
      if (sets <= 0 || reps <= 0) {
        d.errorText = 'Reference sets and reps must be positive';
        hasError = true;
        continue;
      }

      double? barWeight;
      String? platesCsv;
      String? dumbbellsCsv;
      double? increment;

      if (d.loadType == ExerciseLoadType.barbell) {
        barWeight = double.tryParse(d.barWeightController.text.trim());
        if (barWeight == null || !barWeight.isFinite || barWeight <= 0) {
          d.errorText = 'Enter a valid bar weight > 0 kg';
          hasError = true;
          continue;
        }
        final plates = GymWeightProgression.parseWeightListCsv(
          d.platesController.text,
        );
        if (plates == null || plates.isEmpty) {
          d.errorText = 'Enter comma-separated plate weights (e.g. 20, 10, 5, 2.5)';
          hasError = true;
          continue;
        }
        platesCsv = GymWeightProgression.formatWeightListCsv(plates);
      } else if (d.loadType == ExerciseLoadType.dumbbellPerHand ||
          d.loadType == ExerciseLoadType.dumbbellSingle) {
        final dbs = GymWeightProgression.parseWeightListCsv(
          d.dumbbellsController.text,
        );
        if (dbs == null || dbs.isEmpty) {
          d.errorText =
              'Enter comma-separated dumbbell weights (e.g. 5, 7.5, 10, 12.5, 15)';
          hasError = true;
          continue;
        }
        dumbbellsCsv = GymWeightProgression.formatWeightListCsv(dbs);
      } else if (d.loadType == ExerciseLoadType.machine ||
          d.loadType == ExerciseLoadType.assistedMachine) {
        increment = double.tryParse(d.incrementController.text.trim());
        if (increment == null || !increment.isFinite || increment <= 0) {
          d.errorText = 'Enter a valid increment > 0 kg';
          hasError = true;
          continue;
        }
      }

      parsedEntries.add((
        draft: d,
        weight: weight,
        sets: sets,
        reps: reps,
        barWeight: barWeight,
        platesCsv: platesCsv,
        dumbbellsCsv: dumbbellsCsv,
        increment: increment,
      ));
    }

    if (hasError) {
      setState(() {});
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(baselineRepositoryProvider);
      for (final item in parsedEntries) {
        await repo.upsertBaseline(
          exerciseId: item.draft.exercise.id,
          workingWeightKg: item.weight,
          loadType: item.draft.loadType,
          referenceSets: item.sets,
          referenceReps: item.reps,
          barWeightKg: item.barWeight,
          availablePlatesCsv: item.platesCsv,
          availableDumbbellsCsv: item.dumbbellsCsv,
          machineIncrementKg: item.increment,
        );
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.tune_rounded, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              if (widget.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.subtitle!,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _drafts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _buildDraftCard(context, _drafts[index]),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_saving ? 'Saving...' : 'Save Baselines'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraftCard(BuildContext context, _BaselineDraft draft) {
    final colors = Theme.of(context).colorScheme;
    final isAssist = draft.loadType == ExerciseLoadType.assistedMachine;
    final weightLabel = switch (draft.loadType) {
      ExerciseLoadType.barbell => 'Working weight (kg, total incl. bar)',
      ExerciseLoadType.dumbbellPerHand => 'Working weight (kg, per hand)',
      ExerciseLoadType.dumbbellSingle => 'Working weight (kg, single dumbbell)',
      ExerciseLoadType.assistedMachine => 'Starting assistance (kg)',
      _ => 'Working weight (kg, machine display)',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ForgeTheme.recessedColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: draft.errorText != null
              ? Colors.redAccent.withValues(alpha: 0.6)
              : colors.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  draft.exercise.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ExerciseLoadType.label(draft.loadType),
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: draft.weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: weightLabel,
              hintText: isAssist ? 'e.g. 20' : 'e.g. 30',
              isDense: true,
              errorText: draft.errorText,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: draft.setsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: draft.exercise.perSide
                        ? 'Ref sets (per side)'
                        : 'Ref sets',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: draft.repsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: draft.exercise.perSide
                        ? 'Ref reps (per side)'
                        : 'Ref reps',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(
                () => draft.showEquipmentRules = !draft.showEquipmentRules,
              ),
              icon: Icon(
                draft.showEquipmentRules
                    ? Icons.expand_less_rounded
                    : Icons.settings_outlined,
                size: 16,
              ),
              label: const Text('Available gym weights & increments'),
            ),
          ),
          if (draft.showEquipmentRules) ...[
            const SizedBox(height: 6),
            if (draft.loadType == ExerciseLoadType.barbell) ...[
              TextField(
                controller: draft.barWeightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Bar weight (kg)',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: draft.platesController,
                decoration: const InputDecoration(
                  labelText: 'Available plates per side (kg, comma-separated)',
                  hintText: 'e.g. 25, 20, 15, 10, 5, 2.5, 1.25',
                  isDense: true,
                ),
              ),
            ] else if (draft.loadType == ExerciseLoadType.dumbbellPerHand ||
                draft.loadType == ExerciseLoadType.dumbbellSingle) ...[
              TextField(
                controller: draft.dumbbellsController,
                decoration: const InputDecoration(
                  labelText:
                      'Available dumbbell weights per hand (kg, comma-separated)',
                  hintText: 'e.g. 5, 7.5, 10, 12.5, 15, 17.5, 20, 22.5, 25',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: const Text(
                      '5–25 kg (2.5 kg steps)',
                      style: TextStyle(fontSize: 11),
                    ),
                    onPressed: () => setState(() {
                      draft.dumbbellsController.text =
                          GymWeightProgression.formatWeightListCsv(
                            GymWeightProgression.compactGymDumbbellPresetKg,
                          );
                    }),
                  ),
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: const Text(
                      '2.5–50 kg (2.5 kg steps)',
                      style: TextStyle(fontSize: 11),
                    ),
                    onPressed: () => setState(() {
                      draft.dumbbellsController.text =
                          GymWeightProgression.formatWeightListCsv(
                            GymWeightProgression.defaultDumbbellWeightsKg,
                          );
                    }),
                  ),
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: const Text(
                      '1–30 kg (1–5 + 2.5 kg steps)',
                      style: TextStyle(fontSize: 11),
                    ),
                    onPressed: () => setState(() {
                      draft.dumbbellsController.text =
                          GymWeightProgression.formatWeightListCsv(
                            GymWeightProgression
                                .lightPlusStandardDumbbellPresetKg,
                          );
                    }),
                  ),
                ],
              ),
            ] else ...[
              TextField(
                controller: draft.incrementController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Machine increment (kg)',
                  isDense: true,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
