import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/exercises/exercise_identity.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/theme/forge_theme.dart';
import '../data/exercise_swap_catalog.dart';

/// Shows the Quick Exercise Swap bottom sheet.
/// Returns the chosen [ExerciseSwapAlternative] and whether to remember it as preference,
/// or `null` if cancelled.
Future<({ExerciseSwapAlternative alternative, bool remember})?>
showQuickSwapSheet({
  required BuildContext context,
  required SessionExercise exercise,
  required int prescribedSetsCount,
  int? originalTargetReps,
}) {
  return showModalBottomSheet<
    ({ExerciseSwapAlternative alternative, bool remember})
  >(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _QuickSwapSheetWidget(
      exercise: exercise,
      prescribedSetsCount: prescribedSetsCount,
      originalTargetReps: originalTargetReps,
    ),
  );
}

class _QuickSwapSheetWidget extends ConsumerStatefulWidget {
  const _QuickSwapSheetWidget({
    required this.exercise,
    required this.prescribedSetsCount,
    this.originalTargetReps,
  });

  final SessionExercise exercise;
  final int prescribedSetsCount;
  final int? originalTargetReps;

  @override
  ConsumerState<_QuickSwapSheetWidget> createState() =>
      _QuickSwapSheetWidgetState();
}

class _QuickSwapSheetWidgetState extends ConsumerState<_QuickSwapSheetWidget> {
  bool _remember = false;
  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _preferredAltId;
  List<ExerciseSwapAlternative> _recommendations = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    final db = ref.read(databaseProvider);
    final origId =
        ExerciseSwapInfo.tryParse(widget.exercise.notes)?.originalMasteryId ??
        widget.exercise.masteryExerciseId ??
        ExerciseIdentity.canonicalId(widget.exercise);
    final preferences = ExerciseSwapPreferencesService.instance;
    final pref =
        await preferences.getPreferredAlternative(db, origId) ??
        await preferences.getPreferredAlternative(
          db,
          widget.exercise.masteryExerciseId ?? widget.exercise.name,
        );
    final alts = ExerciseSwapCatalog.getAlternatives(
      origId,
      preferredAlternativeId: pref,
    );

    if (mounted) {
      setState(() {
        _preferredAltId = pref;
        _recommendations = alts;
        _loading = false;
      });
    }
  }

  void _selectAlternative(ExerciseSwapAlternative alternative) {
    Navigator.of(context).pop((alternative: alternative, remember: _remember));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final media = MediaQuery.of(context);

    final origId =
        ExerciseSwapInfo.tryParse(widget.exercise.notes)?.originalMasteryId ??
        widget.exercise.masteryExerciseId ??
        ExerciseIdentity.canonicalId(widget.exercise);

    return Container(
      constraints: BoxConstraints(
        maxHeight: media.size.height * 0.85,
        maxWidth: 700,
      ),
      margin: EdgeInsets.only(
        bottom: media.viewInsets.bottom,
        left: media.size.width > 700 ? (media.size.width - 700) / 2 : 0,
        right: media.size.width > 700 ? (media.size.width - 700) / 2 : 0,
      ),
      decoration: BoxDecoration(
        color: ForgeTheme.panelColor(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Grab handle
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.swap_horiz,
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
                          'Quick Exercise Swap',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Original: ${widget.exercise.name} (${widget.exercise.equipment})',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),

            // Body
            Flexible(
              child: _loading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      children: [
                        if (!_isSearching) ...[
                          Row(
                            children: [
                              Text(
                                'RECOMMENDED ALTERNATIVES',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${widget.prescribedSetsCount} sets prescribed',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          if (_recommendations.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'No catalog alternatives mapped for ${widget.exercise.name}. You can pick any exercise from your library using Search below.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            for (final alt in _recommendations) ...[
                              _AlternativeCard(
                                alternative: alt,
                                isPreferred:
                                    _preferredAltId != null &&
                                    ExerciseSwapCatalog.normalizeKey(alt.id) ==
                                        ExerciseSwapCatalog.normalizeKey(
                                          _preferredAltId!,
                                        ),
                                prescribedSets: widget.prescribedSetsCount,
                                originalTargetReps: widget.originalTargetReps,
                                onTap: () => _selectAlternative(alt),
                              ),
                              const SizedBox(height: 10),
                            ],

                          const SizedBox(height: 14),
                          // Search trigger button
                          OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _isSearching = true),
                            icon: const Icon(Icons.search, size: 18),
                            label: const Text(
                              'Search all library exercises...',
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Search view
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back, size: 20),
                                onPressed: () =>
                                    setState(() => _isSearching = false),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  autofocus: true,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Search exercise name or equipment...',
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      size: 20,
                                    ),
                                    suffixIcon: _searchQuery.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.clear,
                                              size: 18,
                                            ),
                                            onPressed: () {
                                              _searchController.clear();
                                              setState(() => _searchQuery = '');
                                            },
                                          )
                                        : null,
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onChanged: (val) =>
                                      setState(() => _searchQuery = val.trim()),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _LibraryExerciseSearchResults(
                            query: _searchQuery,
                            currentExerciseId: widget.exercise.exerciseId,
                            originalMasteryId: origId,
                            prescribedSets: widget.prescribedSetsCount,
                            onSelect: (alt) => _selectAlternative(alt),
                          ),
                        ],
                      ],
                    ),
            ),

            // Bottom Preference Switch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.2),
                border: Border(
                  top: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: _remember,
                    onChanged: (val) =>
                        setState(() => _remember = val ?? false),
                    activeColor: colors.primary,
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _remember = !_remember),
                      child: Text(
                        'Remember this alternative for future workouts',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlternativeCard extends StatelessWidget {
  const _AlternativeCard({
    required this.alternative,
    required this.isPreferred,
    required this.prescribedSets,
    this.originalTargetReps,
    required this.onTap,
  });

  final ExerciseSwapAlternative alternative;
  final bool isPreferred;
  final int prescribedSets;
  final int? originalTargetReps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final reps = alternative.targetReps ?? originalTargetReps;
    final repsText = reps != null ? '$reps reps' : 'Prescribed reps';
    final weightText = alternative.targetWeightKg != null
        ? '${alternative.targetWeightKg} kg${alternative.isPerHand ? '/hand' : ''}'
        : (alternative.equipment.toLowerCase().contains('bodyweight')
              ? 'Bodyweight'
              : 'Target load');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isPreferred
              ? colors.primary.withValues(alpha: 0.6)
              : colors.outlineVariant.withValues(alpha: 0.3),
          width: isPreferred ? 1.5 : 1,
        ),
      ),
      color: isPreferred
          ? colors.primary.withValues(alpha: 0.08)
          : colors.surfaceContainerHighest.withValues(alpha: 0.25),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                alternative.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (isPreferred) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Preferred',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${alternative.equipment} • ${alternative.category}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: alternative.isApproved
                          ? colors.primary.withValues(alpha: 0.15)
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: alternative.isApproved
                            ? colors.primary.withValues(alpha: 0.4)
                            : colors.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      alternative.isApproved ? 'Approved' : 'Custom',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: alternative.isApproved
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (alternative.muscles.isNotEmpty) ...[
                Text(
                  'Muscles: ${alternative.muscles}',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  _Badge(
                    icon: Icons.repeat,
                    text: '$prescribedSets sets × $repsText',
                  ),
                  const SizedBox(width: 8),
                  _Badge(icon: Icons.fitness_center, text: weightText),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Swap', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryExerciseSearchResults extends ConsumerWidget {
  const _LibraryExerciseSearchResults({
    required this.query,
    required this.currentExerciseId,
    required this.originalMasteryId,
    required this.prescribedSets,
    required this.onSelect,
  });

  final String query;
  final int? currentExerciseId;
  final String originalMasteryId;
  final int prescribedSets;
  final void Function(ExerciseSwapAlternative) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return FutureBuilder<List<Exercise>>(
      future: db.select(db.exercises).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final q = query.trim().toLowerCase();
        final list = snapshot.data!.where((e) {
          if (e.id == currentExerciseId) return false;
          if (q.isEmpty) return true;
          return e.name.toLowerCase().contains(q) ||
              e.equipment.toLowerCase().contains(q) ||
              e.category.toLowerCase().contains(q) ||
              e.muscleGroups.toLowerCase().contains(q);
        }).toList()..sort((a, b) => a.name.compareTo(b.name));

        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No exercises found matching "$query".',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          );
        }

        return Column(
          children: [
            for (final ex in list) ...[
              Builder(
                builder: (context) {
                  final isCatalogApproved =
                      ExerciseSwapCatalog.isApprovedSubstitution(
                        originalMasteryId,
                        ex.name,
                      );
                  final alt = ExerciseSwapAlternative(
                    id: ExerciseIdentity.libraryId(ex),
                    name: ex.name,
                    equipment: ex.equipment,
                    category: ex.category,
                    muscles: ex.muscleGroups,
                    isApproved: isCatalogApproved,
                  );
                  return _AlternativeCard(
                    alternative: alt,
                    isPreferred: false,
                    prescribedSets: prescribedSets,
                    onTap: () => onSelect(alt),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}
