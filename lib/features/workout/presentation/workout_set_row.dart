import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/forge_theme.dart';
import '../data/workout_exercise_rules.dart';
import '../data/workout_repository.dart';

String actualSetLabel(SessionSet set, {bool perDumbbell = false}) => [
  if (set.reps != null) '${set.reps} reps',
  if (set.weightKg != null)
    '${set.weightKg} kg${perDumbbell ? ' per dumbbell' : ''}',
  if (set.assistanceKg != null) '${set.assistanceKg} kg assistance',
  if (set.holdSeconds != null) '${set.holdSeconds}s hold',
].join(' / ');

String targetSetLabel(SessionSet set, {bool perDumbbell = false}) {
  final targets = [
    if (set.targetReps != null)
      '${set.targetReps}${set.targetRepsMax != null && set.targetRepsMax != set.targetReps ? '-${set.targetRepsMax}' : ''} reps',
    if (set.targetWeightKg != null)
      set.targetWeightKg! > 0
          ? '${set.targetWeightKg} kg${perDumbbell ? ' per hand' : ''}'
          : 'working weight',
    if (set.targetAssistanceKg != null)
      set.targetAssistanceKg! > 0
          ? '${set.targetAssistanceKg} kg assistance'
          : 'record assistance',
    if (set.targetHoldSeconds != null) '${set.targetHoldSeconds}s manual hold',
  ];
  return targets.isEmpty
      ? 'No prescribed target'
      : 'Target: ${targets.join(' / ')}';
}

String _compactTargetText(
  SessionSet set, {
  required SessionExercise exercise,
  bool perDumbbell = false,
}) {
  final bwAssisted = isBodyweightAssistedExercise(exercise);
  final parts = <String>[
    if (set.targetReps != null)
      '${set.targetReps}${set.targetRepsMax != null && set.targetRepsMax != set.targetReps ? '-${set.targetRepsMax}' : ''} reps',
    if (set.targetHoldSeconds != null) '${set.targetHoldSeconds}s',
    if (!bwAssisted && set.targetWeightKg != null && set.targetWeightKg! > 0)
      '${set.targetWeightKg} kg${perDumbbell ? '/hand' : ''}',
    if (!bwAssisted &&
        set.targetAssistanceKg != null &&
        set.targetAssistanceKg! > 0)
      '≤${set.targetAssistanceKg} kg assist',
  ];
  return parts.isEmpty ? 'Open' : parts.join(' • ');
}

String _formatFieldValue(num value) {
  if (value is int) return value.toString();
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}

class WorkoutSetRow extends StatefulWidget {
  const WorkoutSetRow({
    super.key,
    required this.set,
    required this.exercise,
    required this.index,
    required this.enabled,
    this.canComplete = true,
    required this.onChange,
    this.onComplete,
    required this.onDelete,
    this.isStructureLocked = false,
  });
  final SessionSet set;
  final SessionExercise exercise;
  final int index;
  final bool enabled, canComplete, isStructureLocked;
  final void Function(SetField field, num? value, String? error) onChange;
  final VoidCallback? onComplete;
  final VoidCallback onDelete;
  @override
  State<WorkoutSetRow> createState() => _WorkoutSetRowState();
}

class _WorkoutSetRowState extends State<WorkoutSetRow> {
  final _controllers = <SetField, TextEditingController>{};
  final _focusNodes = <SetField, FocusNode>{};
  final _touched = <SetField, bool>{};
  final _errors = <SetField, String>{};

  Map<SetField, num?> _savedValues(SessionSet s) => {
    SetField.reps: s.reps,
    SetField.weightKg: s.weightKg,
    SetField.assistanceKg: s.assistanceKg,
    SetField.holdSeconds: s.holdSeconds,
  };

  @override
  void initState() {
    super.initState();
    final values = _savedValues(widget.set);
    for (final field in SetField.values) {
      final saved = values[field];
      _touched[field] = saved != null;
      _controllers[field] = TextEditingController(
        text: saved != null ? _formatFieldValue(saved) : '0',
      );
      final node = FocusNode();
      node.addListener(() => _onFocusChange(field, node));
      _focusNodes[field] = node;
    }
  }

  void _onFocusChange(SetField field, FocusNode node) {
    final controller = _controllers[field];
    if (controller == null) return;
    if (node.hasFocus) {
      _selectAll(controller);
    } else if (controller.text.trim().isEmpty) {
      // Restore visual '0' when blurred while empty, keeping untouched/pending state.
      setState(() {
        _touched[field] = false;
        controller.text = '0';
      });
    }
  }

  void _selectAll(TextEditingController controller) {
    if (controller.text.isEmpty) return;
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || controller.text.isEmpty) return;
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
    });
  }

  @override
  void didUpdateWidget(covariant WorkoutSetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final values = _savedValues(widget.set);
    if (oldWidget.set.id != widget.set.id) {
      for (final field in SetField.values) {
        final saved = values[field];
        _touched[field] = saved != null;
        _controllers[field]!.text =
            saved != null ? _formatFieldValue(saved) : '0';
      }
      _errors.clear();
      return;
    }
    // Sync external updates for fields not currently being edited.
    for (final field in SetField.values) {
      if (_focusNodes[field]?.hasFocus == true) continue;
      final saved = values[field];
      if (saved != null) {
        _touched[field] = true;
        final formatted = _formatFieldValue(saved);
        if (_controllers[field]!.text != formatted) {
          _controllers[field]!.text = formatted;
        }
      } else if (_touched[field] != true && _controllers[field]!.text != '0') {
        _controllers[field]!.text = '0';
      }
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  SessionSet _liveSetSnapshot() {
    int? parseWhole(SetField f, int? fallback) {
      if (_touched[f] != true) return null;
      final text = _controllers[f]?.text.trim() ?? '';
      if (text.isEmpty) return null;
      return int.tryParse(text) ?? fallback;
    }

    double? parseDecimal(SetField f, double? fallback) {
      if (_touched[f] != true) return null;
      final text = _controllers[f]?.text.trim() ?? '';
      if (text.isEmpty) return null;
      return double.tryParse(text) ?? fallback;
    }

    return widget.set.copyWith(
      reps: Value(parseWhole(SetField.reps, widget.set.reps)),
      weightKg: Value(parseDecimal(SetField.weightKg, widget.set.weightKg)),
      assistanceKg: Value(
        parseDecimal(SetField.assistanceKg, widget.set.assistanceKg),
      ),
      holdSeconds: Value(
        parseWhole(SetField.holdSeconds, widget.set.holdSeconds),
      ),
    );
  }

  Widget _compactField(SetField field, String unitSuffix) {
    final whole = field == SetField.reps || field == SetField.holdSeconds;
    final hasError = _errors.containsKey(field);
    final isUntouchedZero =
        _touched[field] != true && _controllers[field]?.text == '0';
    final colors = Theme.of(context).colorScheme;
    final narrowScreen = MediaQuery.sizeOf(context).width < 400;

    return SizedBox(
      width: narrowScreen ? 72 : 86,
      child: TextField(
        key: ValueKey('set-${widget.set.id}-${field.name}'),
        controller: _controllers[field],
        focusNode: _focusNodes[field],
        enabled: widget.enabled,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(decimal: !whole),
        textInputAction: TextInputAction.next,
        maxLength: 7,
        onTap: () => _selectAll(_controllers[field]!),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isUntouchedZero
              ? colors.onSurfaceVariant.withValues(alpha: 0.65)
              : colors.onSurface,
        ),
        decoration: InputDecoration(
          hintText: '0',
          suffixText: unitSuffix,
          suffixStyle: const TextStyle(fontSize: 10),
          counterText: '',
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 9,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: hasError
                  ? Colors.redAccent
                  : colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: hasError ? Colors.redAccent : colors.primary,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (raw) {
          final text = raw.trim();
          if (text.isEmpty) {
            setState(() {
              _touched[field] = false;
              _errors.remove(field);
            });
            widget.onChange(field, null, null);
            return;
          }

          final value = whole ? int.tryParse(text) : double.tryParse(text);
          final error = (value == null || !value.isFinite || value < 0)
              ? 'Invalid'
              : null;

          // Explicitly entered values (including 0) are recorded and evaluated normally.
          setState(() {
            _touched[field] = error == null;
            if (error == null) {
              _errors.remove(field);
            } else {
              _errors[field] = error;
            }
          });
          widget.onChange(
            field,
            value,
            error,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dumbbells = usesDumbbells(widget.exercise);
    final liveSet = _liveSetSnapshot();
    final status = _errors.isNotEmpty
        ? SetEvaluationStatus.pending
        : evaluateSetPerformance(widget.exercise, liveSet);

    final bwAssisted = isBodyweightAssistedExercise(widget.exercise);
    final fields = <SetField>[
      if (requiresRepsInput(widget.exercise, widget.set) ||
          widget.set.reps != null)
        SetField.reps,
      if (requiresHoldInput(widget.exercise, widget.set) ||
          widget.set.holdSeconds != null)
        SetField.holdSeconds,
      if (!bwAssisted &&
          (requiresWeightInput(widget.exercise, widget.set) ||
              widget.set.weightKg != null))
        SetField.weightKg,
      if (!bwAssisted &&
          (requiresAssistanceInput(widget.exercise, widget.set) ||
              widget.set.assistanceKg != null))
        SetField.assistanceKg,
    ];

    final colors = Theme.of(context).colorScheme;
    final statusColor = switch (status) {
      SetEvaluationStatus.passed => colors.primary,
      SetEvaluationStatus.failed => Colors.redAccent,
      SetEvaluationStatus.pending =>
        colors.onSurfaceVariant.withValues(alpha: 0.5),
    };
    final statusIcon = switch (status) {
      SetEvaluationStatus.passed => Icons.check_circle_rounded,
      SetEvaluationStatus.failed => Icons.error_rounded,
      SetEvaluationStatus.pending => Icons.radio_button_unchecked_rounded,
    };
    final statusTooltip = switch (status) {
      SetEvaluationStatus.passed => 'Passed target',
      SetEvaluationStatus.failed => 'Below target',
      SetEvaluationStatus.pending => 'Pending input',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: status == SetEvaluationStatus.passed
            ? colors.primary.withValues(alpha: 0.06)
            : status == SetEvaluationStatus.failed
            ? Colors.redAccent.withValues(alpha: 0.05)
            : ForgeTheme.recessedColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status == SetEvaluationStatus.passed
              ? colors.primary.withValues(alpha: 0.45)
              : status == SetEvaluationStatus.failed
              ? Colors.redAccent.withValues(alpha: 0.45)
              : colors.outlineVariant.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          if (!widget.isStructureLocked)
            ReorderableDragStartListener(
              index: widget.index,
              enabled: widget.enabled,
              child: const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Icon(Icons.drag_indicator, size: 16),
              ),
            ),
          if (isUnilateralExercise(widget.exercise))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                formatSetLabel(widget.exercise, widget.index),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            )
          else
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                '${widget.index + 1}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _compactTargetText(
                widget.set,
                exercise: widget.exercise,
                perDumbbell: dumbbells,
              ),
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          for (final field in fields) ...[
            const SizedBox(width: 6),
            switch (field) {
              SetField.reps => _compactField(field, 'reps'),
              SetField.weightKg => _compactField(field, 'kg'),
              SetField.assistanceKg => _compactField(field, 'kg'),
              SetField.holdSeconds => _compactField(field, 's'),
            },
          ],
          const SizedBox(width: 8),
          Tooltip(
            message: statusTooltip,
            child: Icon(statusIcon, size: 20, color: statusColor),
          ),
          if (!widget.isStructureLocked)
            IconButton(
              tooltip: 'Delete set ${widget.index + 1}',
              onPressed: widget.enabled ? widget.onDelete : null,
              icon: const Icon(Icons.close, size: 16),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            ),
        ],
      ),
    );
  }
}
