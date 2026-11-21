import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/forge_theme.dart';
import '../../levels/data/level_loader.dart';
import '../../levels/data/level_providers.dart';
import '../../workout/presentation/workout_launcher.dart';
import '../data/default_program.dart';
import '../data/program_providers.dart';
import '../data/program_repository.dart';
import 'exercise_library_screen.dart';
import 'program_actions.dart';
import 'program_dialogs.dart';
import 'template_editor_screen.dart';

/// Opens a modal sheet providing direct access to Weekly Schedule editing,
/// Workout Templates (and `TemplateEditorScreen`), and `ExerciseLibraryScreen`.
Future<void> showProgramManagementSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ForgeTheme.panelColor(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) => const _ProgramManagementSheet(),
  );
}

class _ProgramManagementSheet extends ConsumerWidget {
  const _ProgramManagementSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final programAsync = ref.watch(programProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: programAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: FilledButton(
                onPressed: () => ref.invalidate(programProvider),
                child: const Text('Retry loading program'),
              ),
            ),
            data: (program) {
              final repo = ref.read(programRepositoryProvider);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_view_week_rounded, color: colors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Program, Schedule & Templates',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ExerciseLibraryScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.fitness_center_rounded, size: 16),
                        label: const Text('Exercise Library'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final id = await editTemplate(context, repo);
                          if (id != null && context.mounted) {
                            Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    TemplateEditorScreen(templateId: id),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('New Template'),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        Text(
                          'WEEKLY SCHEDULE (TAP ANY DAY TO ASSIGN)',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        WeeklySchedule(program: program),
                        const SizedBox(height: 18),
                        Text(
                          'WORKOUT TEMPLATES (${program.templates.length})',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final template in program.templates)
                          Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: ForgeTheme.recessedColor(context),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                template.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${program.entriesFor(template.id).length} exercises • ${locationForTemplate(template.name, template.notes)}',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Start template workout',
                                    icon: Icon(
                                      Icons.play_arrow_rounded,
                                      color: colors.primary,
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                      launchScheduledWorkout(
                                        context,
                                        ref,
                                        template: template,
                                      );
                                    },
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                              onTap: () {
                                Navigator.push<void>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TemplateEditorScreen(
                                      templateId: template.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

Future<void> assignWeekday(
  BuildContext context,
  WidgetRef ref,
  ProgramSnapshot program,
  int weekday,
) async {
  final selected = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              weekdays[weekday - 1],
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.spa_outlined),
            title: const Text('Rest & Recovery'),
            selected: program.templateForDay(weekday) == null,
            onTap: () => Navigator.pop(context, 0),
          ),
          for (final template in program.templates)
            ListTile(
              title: Text(template.name),
              subtitle: Text(
                locationForTemplate(template.name, template.notes),
              ),
              selected: program.templateForDay(weekday)?.id == template.id,
              onTap: () => Navigator.pop(context, template.id),
            ),
        ],
      ),
    ),
  );
  if (selected != null && context.mounted) {
    await programAction(
      context,
      () => ref
          .read(programRepositoryProvider)
          .assignDay(weekday, selected == 0 ? null : selected),
    );
  }
}

class WeeklySchedule extends ConsumerWidget {
  const WeeklySchedule({super.key, required this.program});
  final ProgramSnapshot program;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (var day = 1; day <= 7; day++)
          _WeekdayRow(
            day: day,
            program: program,
            colors: colors,
          ),
      ],
    );
  }
}

class _WeekdayRow extends ConsumerWidget {
  const _WeekdayRow({
    required this.day,
    required this.program,
    required this.colors,
  });

  final int day;
  final ProgramSnapshot program;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final template = program.templateForDay(day);
    final isRest = template == null;
    final trackId = template == null
        ? null
        : trackIdForTemplate(template.name, template.notes);
    final isTechnique =
        template != null && isTechniqueTemplate(template.name, template.notes);
    final location = isRest
        ? 'Rest'
        : locationForTemplate(template.name, template.notes);
    final dayMeta = forgeWeeklyDayMetadata[day];

    int? activeLevelNumber;
    if (trackId != null && !isTechnique) {
      final loaded = ref.watch(trackLoaderProvider(trackId)).value;
      final progress =
          ref.watch(trackProgressStreamProvider(trackId)).value ?? const [];
      if (loaded is TrackLoaded) {
        activeLevelNumber = resolveActiveTrackLevel(
          loaded.track,
          progress,
        )?.number;
      }
    }

    final statusPart = isRest
        ? 'Rest & Recovery'
        : activeLevelNumber != null
        ? '$location • Level $activeLevelNumber'
        : isTechnique
        ? '$location • Technique Session'
        : location;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isRest
                  ? colors.surfaceContainerHighest.withValues(alpha: 0.4)
                  : colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              weekdays[day - 1].substring(0, 3).toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isRest ? colors.onSurfaceVariant : colors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => assignWeekday(context, ref, program, day),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template?.name ?? 'Rest & Recovery',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isRest
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${weekdays[day - 1]} • $statusPart',
                      style: TextStyle(
                        fontSize: 12,
                        color: activeLevelNumber != null
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: activeLevelNumber != null
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    if (!isRest && dayMeta?.coreSessionLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        dayMeta!.coreSessionLabel!,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (!isRest) ...[
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: () =>
                  launchScheduledWorkout(context, ref, template: template),
              icon: const Icon(Icons.play_arrow_rounded, size: 16),
              label: const Text('Start'),
            ),
          ],
          IconButton(
            tooltip: 'Assign day',
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => assignWeekday(context, ref, program, day),
          ),
        ],
      ),
    );
  }
}
