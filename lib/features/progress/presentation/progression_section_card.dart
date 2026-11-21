import 'package:material_ui/material_ui.dart';

import '../../../core/theme/forge_theme.dart';
import '../data/progression_models.dart';

class ProgressionSectionCard extends StatefulWidget {
  const ProgressionSectionCard({
    super.key,
    required this.section,
    this.initiallyExpanded,
  });

  final ProgressionSectionStatus section;
  final bool? initiallyExpanded;

  @override
  State<ProgressionSectionCard> createState() => _ProgressionSectionCardState();
}

class _ProgressionSectionCardState extends State<ProgressionSectionCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    // Unlocked and incomplete sections are expanded by default for convenience
    _expanded =
        widget.initiallyExpanded ??
        (widget.section.isUnlocked && !widget.section.isCompleted);
  }

  @override
  void didUpdateWidget(covariant ProgressionSectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.section.isUnlocked) {
      _expanded = false;
    }
  }

  void _toggle() {
    if (!widget.section.isUnlocked) {
      // Locked sections must not open when tapped
      return;
    }
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final section = widget.section;
    final isLocked = !section.isUnlocked;
    final isCompleted = section.isCompleted;

    final cardBorder = isCompleted
        ? colors.primary.withValues(alpha: 0.4)
        : isLocked
        ? colors.outlineVariant.withValues(alpha: 0.15)
        : colors.primary.withValues(alpha: 0.2);

    return Opacity(
      opacity: isLocked ? 0.55 : 1.0,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: cardBorder, width: isCompleted ? 1.5 : 1.0),
        ),
        margin: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: isLocked ? null : _toggle,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top status bar: Section title + Icon/Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? colors.primary.withValues(alpha: 0.18)
                            : isLocked
                            ? colors.surfaceContainerHighest.withValues(
                                alpha: 0.4,
                              )
                            : colors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isCompleted
                            ? Icons.check_circle_rounded
                            : isLocked
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                        color: isCompleted
                            ? colors.primary
                            : isLocked
                            ? colors.onSurfaceVariant
                            : colors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  section.def.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isLocked
                                        ? colors.onSurfaceVariant
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                              if (isCompleted)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 14,
                                        color: colors.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'COMPLETED',
                                        style: TextStyle(
                                          color: colors.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (isLocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerHighest
                                        .withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'LOCKED',
                                    style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            section.def.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLocked) ...[
                      const SizedBox(width: 8),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 14),

                // Section Progress Bar
                if (!isLocked) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: section.progressFraction,
                      minHeight: 6,
                      backgroundColor: colors.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCompleted
                            ? colors.primary
                            : colors.primary.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${section.completedCount} of ${section.exercises.length} targets met',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${(section.progressFraction * 100).toInt()}%',
                        style: TextStyle(
                          color: isCompleted
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Locked Message
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: ForgeTheme.panelColor(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Complete the previous section to unlock this stage.',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Expanded Exercise List
                if (!isLocked && _expanded) ...[
                  const Divider(height: 24),
                  for (final ex in section.exercises)
                    _ProgressionExerciseRow(exercise: ex),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressionExerciseRow extends StatelessWidget {
  const _ProgressionExerciseRow({required this.exercise});
  final ProgressionExerciseStatus exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDone = exercise.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ForgeTheme.recessedColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDone
              ? colors.primary.withValues(alpha: 0.3)
              : colors.outlineVariant.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isDone
                    ? colors.primary
                    : colors.onSurfaceVariant.withValues(alpha: 0.5),
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  exercise.def.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDone
                      ? colors.primary.withValues(alpha: 0.15)
                      : colors.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isDone ? 'COMPLETED' : 'INCOMPLETE',
                  style: TextStyle(
                    color: isDone ? colors.primary : colors.onSurfaceVariant,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Target: ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      exercise.def.targetDescription,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Best: ${exercise.bestPerformance}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      'Last: ${exercise.lastPracticedLabel}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
