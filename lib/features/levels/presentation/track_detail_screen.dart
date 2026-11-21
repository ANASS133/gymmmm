import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/forge_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../history/presentation/session_detail_screen.dart';
import '../../workout/presentation/workout_session_screen.dart';
import '../data/gym_weight_progression.dart';
import '../data/level_loader.dart';
import '../data/level_models.dart';
import '../data/level_providers.dart';
import 'baseline_setup_sheet.dart';

const _autoSkipAccent = Color(0xFFF5B731);

class TrackDetailScreen extends ConsumerWidget {
  const TrackDetailScreen({super.key, required this.trackId});
  final String trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackAsync = ref.watch(trackLoaderProvider(trackId));
    final defaultTitle = TrackIds.defaultName(trackId);

    return Scaffold(
      appBar: AppBar(title: Text(defaultTitle)),
      body: trackAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error loading track: $err'),
          ),
        ),
        data: (loadResult) => switch (loadResult) {
          TrackNotConfigured() => EmptyState(
            icon: Icons.code_off_rounded,
            title: 'Program not configured',
            message:
                'The level definition file "${LevelAssetLoader.assetPathForTrack(trackId)}" has not been installed yet. Install the JSON file to begin training this track.',
          ),
          TrackLoadError(:final error) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Invalid Track Configuration',
            message: error,
          ),
          TrackLoaded(:final track) => _TrackContent(track: track),
        },
      ),
    );
  }
}

class _TrackContent extends ConsumerStatefulWidget {
  const _TrackContent({required this.track});
  final TrackDefinition track;

  @override
  ConsumerState<_TrackContent> createState() => _TrackContentState();
}

class _TrackContentState extends ConsumerState<_TrackContent> {
  final Map<int, GlobalKey> _levelKeys = {};

  GlobalKey _keyForLevel(int levelNumber) =>
      _levelKeys.putIfAbsent(levelNumber, () => GlobalKey());

  void _jumpToLevel(int levelNumber) {
    final keyContext = _levelKeys[levelNumber]?.currentContext;
    if (keyContext != null) {
      Scrollable.ensureVisible(
        keyContext,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        alignment: 0.15,
      );
    } else {
      showLevelPreviewSheet(
        context,
        track: widget.track,
        initialLevelNumber: levelNumber,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final track = widget.track;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progressList =
        ref.watch(trackProgressStreamProvider(track.trackId)).value ?? [];
    final attemptsList =
        ref.watch(trackAttemptsStreamProvider(track.trackId)).value ?? [];
    final baselines = ref.watch(exerciseBaselineMapProvider);
    final trackBaselineExercises =
        GymWeightProgression.baselineExercisesForTrack(track);
    final configuredBaselineCount = trackBaselineExercises
        .where((e) => baselines.containsKey(e.id))
        .length;

    final progressMap = {for (final p in progressList) p.levelId: p};

    final totalLevels = track.levels.length;
    final passedLevels = progressList.where((p) => p.isPassed).length;
    final autoSkippedLevels = progressList
        .where(
          (p) =>
              p.isPassed &&
              p.completionStatus == LevelCompletionStatus.autoSkipped,
        )
        .length;
    final completedNormally = passedLevels - autoSkippedLevels;
    final progressFraction = totalLevels > 0 ? passedLevels / totalLevels : 0.0;

    // Current active level is the first unlocked level that is not yet passed
    final activeLevel = track.levels.where((lvl) {
      final p = progressMap[lvl.id];
      final unlocked = p?.isUnlocked ?? (lvl.number == 1);
      final passed = p?.isPassed ?? false;
      return unlocked && !passed;
    }).firstOrNull;

    return ListView(
      key: PageStorageKey('track_scroll_${track.trackId}'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        // Track Summary Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: ForgeTheme.panelColor(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: passedLevels == totalLevels && totalLevels > 0
                  ? colors.primary.withValues(alpha: 0.5)
                  : colors.outlineVariant.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.military_tech_rounded,
                      color: colors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.category.toUpperCase(),
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          track.trackName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (activeLevel != null)
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _jumpToLevel(activeLevel.number),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'LEVEL ${activeLevel.number} / $totalLevels',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (activeLevel != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => _jumpToLevel(activeLevel.number),
                      icon: const Icon(Icons.my_location_rounded, size: 16),
                      label: Text(
                        'Jump to Current Level (Level ${activeLevel.number})',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => showLevelPreviewSheet(
                        context,
                        track: track,
                        initialLevelNumber: activeLevel.number,
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 16),
                      label: const Text('Browse 1–80 Previews'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressFraction,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  ),
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      autoSkippedLevels > 0
                          ? '$passedLevels of $totalLevels levels mastered ($completedNormally completed • $autoSkippedLevels auto-skipped)'
                          : '$passedLevels of $totalLevels levels mastered',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(progressFraction * 100).toInt()}%',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (trackBaselineExercises.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.fitness_center_rounded,
                      size: 16,
                      color: configuredBaselineCount ==
                              trackBaselineExercises.length
                          ? colors.primary
                          : _autoSkipAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Working baselines: $configuredBaselineCount / ${trackBaselineExercises.length} configured',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => showBaselineSetupSheet(
                        context,
                        exercises: trackBaselineExercises,
                        existingBaselines: baselines,
                        title: '${track.trackName} Baselines',
                        subtitle:
                            'Set your working weight in kg for each exercise. Changes apply only to future workouts.',
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 16),
                      label: Text(
                        configuredBaselineCount == 0
                            ? 'Set Baselines'
                            : 'Edit Baselines',
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'SECTIONS & CHALLENGES',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),

        // Section Cards (all 80 levels organized into sections of 10)
        for (final section in track.sections)
          _SectionExpandableCard(
            key: PageStorageKey('sec_${track.trackId}_${section.id}'),
            track: track,
            section: section,
            levels: track.getLevelsForSection(section),
            progressMap: progressMap,
            attemptsList: attemptsList,
            baselines: baselines,
            activeLevelNumber: activeLevel?.number,
            keyForLevel: _keyForLevel,
          ),
      ],
    );
  }
}

class _SectionExpandableCard extends StatefulWidget {
  const _SectionExpandableCard({
    super.key,
    required this.track,
    required this.section,
    required this.levels,
    required this.progressMap,
    required this.attemptsList,
    required this.baselines,
    required this.activeLevelNumber,
    required this.keyForLevel,
  });

  final TrackDefinition track;
  final SectionDefinition section;
  final List<LevelDefinition> levels;
  final Map<String, LevelProgressRecord> progressMap;
  final List<LevelAttempt> attemptsList;
  final Map<String, ExerciseBaseline> baselines;
  final int? activeLevelNumber;
  final GlobalKey Function(int levelNumber) keyForLevel;

  @override
  State<_SectionExpandableCard> createState() => _SectionExpandableCardState();
}

class _SectionExpandableCardState extends State<_SectionExpandableCard> {
  late bool _expanded = _containsActiveLevel;

  bool get _containsActiveLevel {
    final active = widget.activeLevelNumber;
    if (active == null) return widget.section.order == 1;
    return active >= widget.section.levelStart &&
        active <= widget.section.levelEnd;
  }

  @override
  void didUpdateWidget(covariant _SectionExpandableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeLevelNumber != widget.activeLevelNumber &&
        _containsActiveLevel) {
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final passedCount = widget.levels.where((lvl) {
      return widget.progressMap[lvl.id]?.isPassed ?? false;
    }).length;

    final isSectionComplete =
        widget.levels.isNotEmpty && passedCount == widget.levels.length;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSectionComplete
              ? colors.primary.withValues(alpha: 0.4)
              : colors.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSectionComplete
                          ? colors.primary.withValues(alpha: 0.2)
                          : colors.surfaceContainerHighest.withValues(
                              alpha: 0.4,
                            ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isSectionComplete
                          ? Icons.check_circle_rounded
                          : Icons.layers_rounded,
                      color: isSectionComplete
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.section.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          widget.section.subtitle.isNotEmpty
                              ? 'Levels ${widget.section.levelStart}–${widget.section.levelEnd} • ${widget.section.subtitle}'
                              : 'Levels ${widget.section.levelStart}–${widget.section.levelEnd}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$passedCount/${widget.levels.length}',
                    style: TextStyle(
                      color: isSectionComplete
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Compact 10-number pill grid so all 80 levels are 1-tap previewable
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final lvl in widget.levels)
                  _LevelNumberPill(
                    level: lvl,
                    progress: widget.progressMap[lvl.id],
                    onTap: () => showLevelPreviewSheet(
                      context,
                      track: widget.track,
                      initialLevelNumber: lvl.number,
                    ),
                  ),
              ],
            ),
            if (_expanded) ...[
              const Divider(height: 24),
              for (final lvl in widget.levels)
                Container(
                  key: widget.keyForLevel(lvl.number),
                  child: _LevelTile(
                    track: widget.track,
                    level: lvl,
                    progress: widget.progressMap[lvl.id],
                    attempts: widget.attemptsList
                        .where((a) => a.levelNumber == lvl.number)
                        .toList(),
                    allAttempts: widget.attemptsList,
                    baselines: widget.baselines,
                    activeLevelNumber: widget.activeLevelNumber,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LevelNumberPill extends StatelessWidget {
  const _LevelNumberPill({
    required this.level,
    required this.progress,
    required this.onTap,
  });

  final LevelDefinition level;
  final LevelProgressRecord? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isUnlocked = progress?.isUnlocked ?? (level.number == 1);
    final isPassed = progress?.isPassed ?? false;
    final isAutoSkipped =
        isPassed &&
        progress?.completionStatus == LevelCompletionStatus.autoSkipped;
    final isCompletedNormally = isPassed && !isAutoSkipped;
    final isAvailable = isUnlocked && !isPassed;

    final bgColor = isCompletedNormally
        ? colors.primary.withValues(alpha: 0.22)
        : isAutoSkipped
        ? _autoSkipAccent.withValues(alpha: 0.18)
        : isAvailable
        ? colors.primary.withValues(alpha: 0.12)
        : colors.surfaceContainerHighest.withValues(alpha: 0.28);

    final borderColor = isCompletedNormally
        ? colors.primary.withValues(alpha: 0.6)
        : isAutoSkipped
        ? _autoSkipAccent.withValues(alpha: 0.65)
        : isAvailable
        ? colors.primary
        : colors.outlineVariant.withValues(alpha: 0.18);

    final textColor = isCompletedNormally
        ? colors.primary
        : isAutoSkipped
        ? _autoSkipAccent
        : isAvailable
        ? colors.primary
        : colors.onSurfaceVariant.withValues(alpha: 0.65);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: isAvailable ? 1.6 : 1.0,
          ),
        ),
        child: Text(
          '${level.number}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.track,
    required this.level,
    required this.progress,
    required this.attempts,
    required this.allAttempts,
    required this.baselines,
    required this.activeLevelNumber,
  });

  final TrackDefinition track;
  final LevelDefinition level;
  final LevelProgressRecord? progress;
  final List<LevelAttempt> attempts;
  final List<LevelAttempt> allAttempts;
  final Map<String, ExerciseBaseline> baselines;
  final int? activeLevelNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final resolvedLevel = GymWeightProgression.resolveLevel(level, baselines);

    final isUnlocked = progress?.isUnlocked ?? (level.number == 1);
    final isPassed = progress?.isPassed ?? false;
    final isAutoSkipped =
        isPassed &&
        progress?.completionStatus == LevelCompletionStatus.autoSkipped;
    final isCompletedNormally = isPassed && !isAutoSkipped;
    final isAvailable = isUnlocked && !isPassed;

    final qualifyingAttempt = isAutoSkipped &&
            progress?.autoSkippedByAttemptId != null
        ? allAttempts
            .where((a) => a.id == progress!.autoSkippedByAttemptId)
            .firstOrNull
        : null;

    final borderColor = isCompletedNormally
        ? colors.primary.withValues(alpha: 0.4)
        : isAutoSkipped
        ? _autoSkipAccent.withValues(alpha: 0.45)
        : isAvailable
        ? colors.primary.withValues(alpha: 0.25)
        : colors.outlineVariant.withValues(alpha: 0.1);

    final badgeBgColor = isCompletedNormally
        ? colors.primary.withValues(alpha: 0.2)
        : isAutoSkipped
        ? _autoSkipAccent.withValues(alpha: 0.18)
        : isAvailable
        ? colors.primary.withValues(alpha: 0.1)
        : colors.surfaceContainerHighest.withValues(alpha: 0.3);

    final statusLabel = isCompletedNormally
        ? 'COMPLETED'
        : isAutoSkipped
        ? 'AUTO-SKIPPED'
        : isAvailable
        ? 'AVAILABLE'
        : 'LOCKED';

    final statusColor = isCompletedNormally
        ? colors.primary
        : isAutoSkipped
        ? _autoSkipAccent
        : isAvailable
        ? colors.primary
        : colors.onSurfaceVariant;

    final subtitleText = isCompletedNormally
        ? 'Completed • ${attempts.length} ${attempts.length == 1 ? 'attempt' : 'attempts'}'
        : isAutoSkipped
        ? (qualifyingAttempt != null
            ? 'Auto-skipped • Qualified via Level ${qualifyingAttempt.levelNumber}'
            : 'Auto-skipped • Tap to inspect details')
        : isAvailable
        ? '${level.exercises.length} exercises • Active Challenge'
        : 'Complete Level ${level.number - 1} to unlock';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: ForgeTheme.recessedColor(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: badgeBgColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompletedNormally
                ? Icon(Icons.check_rounded, color: colors.primary, size: 20)
                : isAutoSkipped
                ? const Icon(
                    Icons.fast_forward_rounded,
                    color: _autoSkipAccent,
                    size: 20,
                  )
                : isAvailable
                ? Text(
                    '${level.number}',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  )
                : Icon(
                    Icons.lock_rounded,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                    size: 16,
                  ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                level.title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: isUnlocked ? colors.onSurface : colors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: statusColor.withValues(alpha: 0.35)),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          subtitleText,
          style: TextStyle(
            color: isCompletedNormally
                ? colors.primary
                : isAutoSkipped
                ? _autoSkipAccent
                : colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (isAutoSkipped) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: _autoSkipAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _autoSkipAccent.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.fast_forward_rounded,
                        size: 16,
                        color: _autoSkipAccent,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'AUTO-SKIPPED DETAILS',
                        style: TextStyle(
                          color: _autoSkipAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    progress?.autoSkipReason ??
                        'Automatically completed by a qualifying workout attempt that satisfied every required exercise and set.',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  if (qualifyingAttempt != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Qualifying attempt: Level ${qualifyingAttempt.levelNumber} '
                      '(Attempt #${qualifyingAttempt.id} • ${_formatDate(qualifyingAttempt.completedAt ?? qualifyingAttempt.startedAt)})',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (progress?.autoSkippedBySessionId != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SessionDetailScreen(
                              sessionId: progress!.autoSkippedBySessionId!,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('Inspect Qualifying Workout'),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (level.description.isNotEmpty) ...[
            Text(
              level.description,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Exercise Requirements List
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ForgeTheme.panelColor(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXERCISE REQUIREMENTS',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                for (final resolvedEx in resolvedLevel.exercises)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.arrow_right_rounded,
                          size: 16,
                          color: resolvedEx.isMissingBaseline
                              ? _autoSkipAccent
                              : colors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                resolvedEx.exercise.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                resolvedEx.targetSummary,
                                style: TextStyle(
                                  color: resolvedEx.isMissingBaseline
                                      ? _autoSkipAccent
                                      : colors.onSurfaceVariant,
                                  fontSize: 11,
                                  fontWeight: resolvedEx.isMissingBaseline
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                               if (resolvedEx.equipmentWarning != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.warning_amber_rounded,
                                        size: 13,
                                        color: _autoSkipAccent,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          resolvedEx.equipmentWarning!,
                                          style: const TextStyle(
                                            color: _autoSkipAccent,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (resolvedEx.exercise.notes.isNotEmpty)
                                Text(
                                  resolvedEx.exercise.notes,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant.withValues(
                                      alpha: 0.7,
                                    ),
                                    fontSize: 10,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (resolvedLevel.equipmentWarningExercises.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => showBaselineSetupSheet(
                        context,
                        exercises: [
                          for (final r
                              in resolvedLevel.equipmentWarningExercises)
                            r.exercise,
                        ],
                        existingBaselines: baselines,
                        title: 'Adjust Equipment or Baseline',
                        subtitle:
                            'Customize your available gym weights (e.g. dumbbell rack) or adjust your working baseline for future attempts.',
                        initiallyShowEquipmentRules: true,
                      ),
                      icon: const Icon(
                        Icons.tune_rounded,
                        size: 15,
                        color: _autoSkipAccent,
                      ),
                      label: const Text(
                        'Configure Equipment / Baseline',
                        style: TextStyle(
                          color: _autoSkipAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Attempt History if any
          if (attempts.isNotEmpty) ...[
            Text(
              'RECENT ATTEMPTS (${attempts.length})',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            for (final att in attempts.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      att.isPassed
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 14,
                      color: att.isPassed ? colors.primary : Colors.redAccent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      att.isPassed ? 'Passed' : 'Failed',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        color: att.isPassed ? colors.primary : Colors.redAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        att.evaluationNotes,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],

          // Start Challenge Button or Locked State + Preview Navigation
          if (isUnlocked)
            Consumer(
              builder: (context, ref, _) {
                return SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _startOrRepeatLevel(
                      context,
                      ref,
                      track: track,
                      level: level,
                      resolvedLevel: resolvedLevel,
                      baselines: baselines,
                    ),
                    icon: Icon(
                      isPassed
                          ? Icons.replay_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      isPassed
                          ? 'Repeat Level ${level.number}'
                          : 'Start Level ${level.number}',
                    ),
                  ),
                );
              },
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      activeLevelNumber != null &&
                              activeLevelNumber! < level.number - 1
                          ? 'Locked — Currently at Level $activeLevelNumber. Complete Level ${level.number - 1} to unlock Level ${level.number}.'
                          : 'Complete Level ${level.number - 1} to unlock this stage.',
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
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.lock_rounded, size: 16),
                label: Text(
                  'Locked • Complete Level ${level.number - 1} First',
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => showLevelPreviewSheet(
                context,
                track: track,
                initialLevelNumber: level.number,
              ),
              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
              label: Text(
                'Level ${level.number} Preview & Prev / Next Navigation',
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// Unified validation, launch, resume, and finalization pipeline for mastery
/// levels across Home, Weekly Schedule, and Mastery Track screens.
Future<void> launchOrRepeatMasteryLevel(
  BuildContext context,
  WidgetRef ref, {
  required TrackDefinition track,
  required LevelDefinition level,
  int? existingSessionId,
}) async {
  if (existingSessionId == null) {
    var baselines = ref.read(exerciseBaselineMapProvider);
    var resolvedLevel = GymWeightProgression.resolveLevel(level, baselines);

    if (!resolvedLevel.hasAllRequiredBaselines) {
      final configured = await showBaselineSetupSheet(
        context,
        exercises: resolvedLevel.missingBaselineExercises,
        existingBaselines: baselines,
        title: 'Configure Starting Baselines',
        subtitle:
            'Enter your working weights in kg to calculate exact targets for Level ${level.number}.',
        requireAll: true,
      );
      if (!configured || !context.mounted) return;
      baselines = ref.read(exerciseBaselineMapProvider);
      resolvedLevel = GymWeightProgression.resolveLevel(level, baselines);
      if (!resolvedLevel.hasAllRequiredBaselines) return;
    }

    if (resolvedLevel.exercises.any((e) => e.exceedsAvailableEquipment)) {
      final warningExercises = [
        for (final r in resolvedLevel.equipmentWarningExercises) r.exercise,
      ];
      final configured = await showBaselineSetupSheet(
        context,
        exercises: warningExercises,
        existingBaselines: baselines,
        title: 'Target Exceeds Available Equipment',
        subtitle:
            'One or more targets for Level ${level.number} exceed your configured available gym weights. Update your available equipment list or adjust your prospective baseline before starting.',
        requireAll: true,
        initiallyShowEquipmentRules: true,
      );
      if (!configured || !context.mounted) return;
      baselines = ref.read(exerciseBaselineMapProvider);
      resolvedLevel = GymWeightProgression.resolveLevel(level, baselines);
      if (resolvedLevel.exercises.any((e) => e.exceedsAvailableEquipment)) {
        return;
      }
    }
  }

  final repo = ref.read(levelRepositoryProvider);
  final sessionId =
      existingSessionId ??
      await repo.startLevelSession(
        track: track,
        level: level,
      );
  if (!context.mounted) return;
  final outcome = await Navigator.push<WorkoutSessionOutcome>(
    context,
    MaterialPageRoute(
      builder: (_) => WorkoutSessionScreen(sessionId: sessionId),
    ),
  );
  // Discarding a workout removes the unfinished session and must not record a
  // LevelAttempt or increment attemptsCount. Only completed attempts finalize.
  if (outcome == WorkoutSessionOutcome.completed) {
    final result = await repo.finalizeLevelAttempt(
      track: track,
      level: level,
      sessionId: sessionId,
      isAbandoned: false,
    );
    if (context.mounted) {
      final latestBaselines = ref.read(exerciseBaselineMapProvider);
      await showLevelCompletionSummaryDialog(
        context,
        track: track,
        level: level,
        result: result,
        resolvedLevel: GymWeightProgression.resolveLevel(
          level,
          latestBaselines,
        ),
      );
    }
  }
}

Future<void> _startOrRepeatLevel(
  BuildContext context,
  WidgetRef ref, {
  required TrackDefinition track,
  required LevelDefinition level,
  required ResolvedLevelTargets resolvedLevel,
  required Map<String, ExerciseBaseline> baselines,
}) => launchOrRepeatMasteryLevel(
  context,
  ref,
  track: track,
  level: level,
);

/// Interactive Level Preview modal sheet allowing users to inspect any level
/// (1–80, including locked levels) and step between previous/next levels or
/// jump directly to the current available level without losing list scroll position.
Future<void> showLevelPreviewSheet(
  BuildContext context, {
  required TrackDefinition track,
  required int initialLevelNumber,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ForgeTheme.panelColor(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) => _LevelPreviewSheet(
      track: track,
      initialLevelNumber: initialLevelNumber,
    ),
  );
}

class _LevelPreviewSheet extends ConsumerStatefulWidget {
  const _LevelPreviewSheet({
    required this.track,
    required this.initialLevelNumber,
  });

  final TrackDefinition track;
  final int initialLevelNumber;

  @override
  ConsumerState<_LevelPreviewSheet> createState() => _LevelPreviewSheetState();
}

class _LevelPreviewSheetState extends ConsumerState<_LevelPreviewSheet> {
  late int _levelNumber = widget.initialLevelNumber;

  @override
  Widget build(BuildContext context) {
    final track = widget.track;
    final colors = Theme.of(context).colorScheme;
    final totalLevels = track.levels.length;
    final level =
        track.getLevelByNumber(_levelNumber) ?? track.levels.first;

    final progressList =
        ref.watch(trackProgressStreamProvider(track.trackId)).value ?? [];
    final baselines = ref.watch(exerciseBaselineMapProvider);

    final progressMap = {for (final p in progressList) p.levelId: p};
    final progress = progressMap[level.id];
    final activeLevel = track.levels.where((lvl) {
      final p = progressMap[lvl.id];
      final unlocked = p?.isUnlocked ?? (lvl.number == 1);
      final passed = p?.isPassed ?? false;
      return unlocked && !passed;
    }).firstOrNull;

    final isUnlocked = progress?.isUnlocked ?? (level.number == 1);
    final isPassed = progress?.isPassed ?? false;
    final isAutoSkipped =
        isPassed &&
        progress?.completionStatus == LevelCompletionStatus.autoSkipped;
    final isCompletedNormally = isPassed && !isAutoSkipped;
    final isAvailable = isUnlocked && !isPassed;

    final statusLabel = isCompletedNormally
        ? 'COMPLETED'
        : isAutoSkipped
        ? 'AUTO-SKIPPED'
        : isAvailable
        ? 'AVAILABLE'
        : 'LOCKED';
    final statusColor = isCompletedNormally
        ? colors.primary
        : isAutoSkipped
        ? _autoSkipAccent
        : isAvailable
        ? colors.primary
        : colors.onSurfaceVariant;

    final resolvedLevel = GymWeightProgression.resolveLevel(level, baselines);
    final section = track.sections
        .where(
          (s) =>
              s.id == level.sectionId ||
              (level.number >= s.levelStart && level.number <= s.levelEnd),
        )
        .firstOrNull;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Prev / Next Navigation Header
              Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Previous level',
                    onPressed: _levelNumber > 1
                        ? () => setState(() => _levelNumber--)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'LEVEL ${level.number} / $totalLevels',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        if (section != null)
                          Text(
                            section.title,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Next level',
                    onPressed: _levelNumber < totalLevels
                        ? () => setState(() => _levelNumber++)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Close preview',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      level.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              if (activeLevel != null && activeLevel.number != level.number) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _levelNumber = activeLevel.number),
                    icon: const Icon(Icons.my_location_rounded, size: 16),
                    label: Text(
                      'Jump to Current Available (Level ${activeLevel.number})',
                    ),
                  ),
                ),
              ],
              const Divider(height: 20),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (level.description.isNotEmpty) ...[
                      Text(
                        level.description,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (isAutoSkipped && progress?.autoSkipReason != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: _autoSkipAccent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _autoSkipAccent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          progress!.autoSkipReason!,
                          style: const TextStyle(fontSize: 12, height: 1.35),
                        ),
                      ),
                    ],
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: ForgeTheme.recessedColor(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WORKOUT REQUIREMENTS (${resolvedLevel.exercises.length} EXERCISES)',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final resolvedEx in resolvedLevel.exercises)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.arrow_right_rounded,
                                    size: 18,
                                    color: resolvedEx.isMissingBaseline
                                        ? _autoSkipAccent
                                        : colors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${resolvedEx.exercise.name} (${resolvedEx.exercise.equipment})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          resolvedEx.targetSummary,
                                          style: TextStyle(
                                            color: resolvedEx.isMissingBaseline
                                                ? _autoSkipAccent
                                                : colors.primary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                         if (resolvedEx.equipmentWarning != null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 3,
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Icon(
                                                  Icons.warning_amber_rounded,
                                                  size: 14,
                                                  color: _autoSkipAccent,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    resolvedEx
                                                        .equipmentWarning!,
                                                    style: const TextStyle(
                                                      color: _autoSkipAccent,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        if (resolvedEx.exercise.notes.isNotEmpty)
                                          Text(
                                            resolvedEx.exercise.notes,
                                            style: TextStyle(
                                              color: colors.onSurfaceVariant,
                                              fontSize: 11,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (resolvedLevel
                              .equipmentWarningExercises
                              .isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: OutlinedButton.icon(
                                onPressed: () => showBaselineSetupSheet(
                                  context,
                                  exercises: [
                                    for (final r
                                        in resolvedLevel
                                            .equipmentWarningExercises)
                                      r.exercise,
                                  ],
                                  existingBaselines: baselines,
                                  title: 'Adjust Equipment or Baseline',
                                  subtitle:
                                      'Customize your available gym weights (e.g. dumbbell rack) or adjust your working baseline for future attempts.',
                                  initiallyShowEquipmentRules: true,
                                ),
                                icon: const Icon(
                                  Icons.tune_rounded,
                                  size: 16,
                                  color: _autoSkipAccent,
                                ),
                                label: const Text(
                                  'Configure Equipment / Baseline',
                                  style: TextStyle(
                                    color: _autoSkipAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!isUnlocked) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(
                            alpha: 0.35,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                activeLevel != null &&
                                        activeLevel.number < level.number - 1
                                    ? 'Locked — Your current unlocked challenge is Level ${activeLevel.number}. Complete Level ${level.number - 1} to unlock Level ${level.number}.'
                                    : 'Locked — Complete Level ${level.number - 1} to unlock Level ${level.number}.',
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
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (isUnlocked)
                FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _startOrRepeatLevel(
                      context,
                      ref,
                      track: track,
                      level: level,
                      resolvedLevel: resolvedLevel,
                      baselines: baselines,
                    );
                  },
                  icon: Icon(
                    isPassed ? Icons.replay_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    isPassed
                        ? 'Repeat Level ${level.number}'
                        : 'Start Level ${level.number}',
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.lock_rounded, size: 16),
                  label: Text(
                    'Start Workout (Locked • Complete Level ${level.number - 1})',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showLevelCompletionSummaryDialog(
  BuildContext context, {
  required TrackDefinition track,
  required LevelDefinition level,
  required LevelEvaluationResult result,
  ResolvedLevelTargets? resolvedLevel,
}) {
  final colors = Theme.of(context).colorScheme;
  final skipped = result.autoSkippedLevelNumbers;
  final skippedLabel = skipped.length == 1
      ? 'Level ${skipped.first}'
      : 'Levels ${skipped.join(', ')}';
  final weightedTargets = [
    if (resolvedLevel != null)
      for (final ex in resolvedLevel.exercises)
        if (ex.resolvedTargetWeightKg != null ||
            ex.resolvedTargetAssistanceKg != null)
          ex,
  ];

  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: ForgeTheme.panelColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: result.isPassed
              ? colors.primary.withValues(alpha: 0.45)
              : Colors.redAccent.withValues(alpha: 0.45),
        ),
      ),
      title: Row(
        children: [
          Icon(
            result.isPassed
                ? (skipped.isNotEmpty
                    ? Icons.bolt_rounded
                    : Icons.check_circle_rounded)
                : Icons.cancel_outlined,
            color: result.isPassed ? colors.primary : Colors.redAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              result.isPassed
                  ? 'Workout Completed!'
                  : 'Level ${level.number} Not Passed',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result.isPassed) ...[
            _SummaryBullet(
              icon: Icons.check_rounded,
              color: colors.primary,
              text: 'Current level completed: Level ${level.number}',
            ),
            if (skipped.isNotEmpty) ...[
              const SizedBox(height: 8),
              _SummaryBullet(
                icon: Icons.fast_forward_rounded,
                color: _autoSkipAccent,
                text: 'Automatically completed: $skippedLabel',
              ),
            ],
            const SizedBox(height: 8),
            if (result.nextUnlockedLevelNumber != null)
              _SummaryBullet(
                icon: Icons.lock_open_rounded,
                color: colors.primary,
                text:
                    'Next unlocked level: Level ${result.nextUnlockedLevelNumber}',
              )
            else if (result.trackCompleted)
              _SummaryBullet(
                icon: Icons.military_tech_rounded,
                color: colors.primary,
                text:
                    'Track mastered: All ${track.levels.length} levels completed!',
              ),
            if (weightedTargets.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'TARGET LOADS COMPLETED',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              for (final ex in weightedTargets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${ex.exercise.name} — ${ex.targetSummary}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ] else ...[
            Text(
              result.failureReason ??
                  'Not all required exercises and sets met Level ${level.number} targets.',
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.4),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
}

class _SummaryBullet extends StatelessWidget {
  const _SummaryBullet({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
