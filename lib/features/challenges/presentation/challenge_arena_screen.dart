import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../history/presentation/session_detail_screen.dart';
import '../data/challenge_catalog.dart';
import '../data/challenge_providers.dart';
import '../data/challenge_repository.dart';

Color _medalColor(BuildContext context, int tier) =>
    (Theme.of(context).brightness == Brightness.dark
    ? const [Color(0xFFE2A574), Color(0xFFC0C0C0), Color(0xFFFFD700)]
    : const [Color(0xFF8D491B), Color(0xFF58616B), Color(0xFF806000)])[tier];

void _openAttempt(BuildContext context, ChallengeDefinition challenge) {
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => ChallengeAttemptScreen(challenge: challenge),
    ),
  );
}

void _showRules(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How medals work',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            const Text(
              'Every challenge is available from the start. Earn Bronze, Silver and Gold '
              'from clean repetitions or manually recorded hold seconds in ONE set. '
              'Sets and workouts are never added together.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Matching results from completed workouts count automatically. '
              'Standalone attempts are optional and do not change mastery levels or your weekly schedule. '
              'Technique is self-reported; assisted variations do not qualify.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Earned medals retain their original qualifying result and target, '
              'even if future targets change. Inspect these in challenge details.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Goals are initial achievement targets, not medical advice or '
              'individualized performance guarantees.',
            ),
          ],
        ),
      ),
    ),
  );
}

class ChallengeArenaScreen extends ConsumerStatefulWidget {
  const ChallengeArenaScreen({super.key});
  @override
  ConsumerState<ChallengeArenaScreen> createState() => _ChallengeArenaState();
}

class _ChallengeArenaState extends ConsumerState<ChallengeArenaScreen> {
  String _category = 'All';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Challenge Arena'),
      actions: [
        IconButton(
          tooltip: 'How medals work',
          icon: const Icon(Icons.info_outline),
          onPressed: () => _showRules(context),
        ),
      ],
    ),
    body: ref
        .watch(challengeArenaProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              _Retry(onRetry: () => ref.invalidate(challengeArenaProvider)),
          data: (arena) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ArenaSummary(arena: arena),
                          const SizedBox(height: 20),
                          Text(
                            'Find your next medal',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final category in [
                                'All',
                                ...challengeCategories,
                              ])
                                ChoiceChip(
                                  label: Text(
                                    '$category (${category == 'All' ? challengeCatalog.length : challengeCatalog.where((c) => c.category == category).length})',
                                  ),
                                  selected: category == _category,
                                  onSelected: (_) =>
                                      setState(() => _category = category),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ),
                  for (final category in challengeCategories)
                    if (_category == 'All' || _category == category) ...[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            category,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        sliver: SliverList.list(
                          children: [
                            for (final c in challengeCatalog.where(
                              (c) => c.category == category,
                            ))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ChallengeCard(
                                  challenge: c,
                                  arena: arena,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                ],
              ),
            ),
          ),
        ),
  );
}

class _ArenaSummary extends StatelessWidget {
  const _ArenaSummary({required this.arena});
  final ArenaSnapshot arena;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.emoji_events_outlined,
            color: Theme.of(context).colorScheme.primary,
            size: 30,
          ),
          const SizedBox(height: 12),
          Text(
            '${arena.medals.length} medals earned',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text('${arena.verifiedMedals} historical awards currently verified'),
          Text(
            '${challengeCatalog.length * 3} available medals · ${arena.completed} Gold challenges',
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: arena.verifiedMedals / (challengeCatalog.length * 3),
            semanticsLabel: 'Overall medal progress',
            semanticsValue:
                '${arena.verifiedMedals} of ${challengeCatalog.length * 3} medals verified',
          ),
          const SizedBox(height: 12),
          const Text('All challenges available. One clean set at a time.'),
        ],
      ),
    ),
  );
}

String _bestLabel(ChallengeDefinition c, ArenaSnapshot arena) {
  final best = arena.bestFor(c.id);
  return best == null
      ? 'Personal Best: no attempt yet'
      : 'Personal Best: $best ${c.unit}';
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge, required this.arena});
  final ChallengeDefinition challenge;
  final ArenaSnapshot arena;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => ChallengeDetailScreen(challenge: challenge),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    challenge.name,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
            const SizedBox(height: 6),
            Text(_bestLabel(challenge, arena)),
            const SizedBox(height: 14),
            _Medals(challenge: challenge, arena: arena),
            const SizedBox(height: 16),
            _NextGoal(challenge: challenge, arena: arena),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: const Text('Log attempt'),
                onPressed: () => _openAttempt(context, challenge),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NextGoal extends StatelessWidget {
  const _NextGoal({required this.challenge, required this.arena});
  final ChallengeDefinition challenge;
  final ArenaSnapshot arena;

  @override
  Widget build(BuildContext context) {
    final earned = [
      0,
      1,
      2,
    ].where((tier) => arena.currentlyQualifies(challenge, tier)).toSet();
    final next = [0, 1, 2].where((tier) => !earned.contains(tier)).firstOrNull;
    if (next == null) {
      return Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'All current targets verified. Keep building your best.',
            ),
          ),
        ],
      );
    }
    final best = arena.bestFor(challenge.id) ?? 0;
    final target = challenge.targets[next];
    final remaining = (target - best).clamp(0, target);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Next: ${medalNames[next]} · ${remaining == 0 ? 'Log a new qualifying set' : '$remaining ${challenge.unit} to go'}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (best / target).clamp(0.0, 1.0).toDouble(),
          semanticsLabel: 'Progress toward ${medalNames[next]}',
          semanticsValue: '$best of $target ${challenge.unit}',
        ),
      ],
    );
  }
}

class _Medals extends StatelessWidget {
  const _Medals({required this.challenge, required this.arena});
  final ChallengeDefinition challenge;
  final ArenaSnapshot arena;

  @override
  Widget build(BuildContext context) {
    final medals = arena.medalsFor(challenge.id);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var tier = 0; tier < 3; tier++)
          _MedalBadge(
            tier: tier,
            earned: medals.any((m) => m.tier == tier),
            verified: arena.currentlyQualifies(challenge, tier),
            target: '${challenge.targets[tier]} ${challenge.unit}',
          ),
      ],
    );
  }
}

class _MedalBadge extends StatelessWidget {
  const _MedalBadge({
    required this.tier,
    required this.earned,
    this.target,
    this.verified,
  });
  final int tier;
  final bool earned;
  final String? target;
  final bool? verified;

  @override
  Widget build(BuildContext context) {
    final color = _medalColor(context, tier);
    final current = verified ?? earned;
    return Semantics(
      label:
          '${medalNames[tier]}${target == null ? '' : ', $target'}, ${current
              ? 'currently qualified'
              : earned
              ? 'historical medal, current target unverified'
              : 'not earned yet'}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: current ? color.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: earned
                  ? color
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                current
                    ? Icons.military_tech_rounded
                    : Icons.military_tech_outlined,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text('${medalNames[tier]}${target == null ? '' : ' $target'}'),
              if (earned && !current) const Text(' · retained'),
              if (current) ...[
                const SizedBox(width: 4),
                Icon(Icons.check_rounded, size: 16, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ChallengeDetailScreen extends ConsumerWidget {
  const ChallengeDetailScreen({super.key, required this.challenge});
  final ChallengeDefinition challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(challenge.name)),
    body: ref
        .watch(challengeArenaProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              _Retry(onRetry: () => ref.invalidate(challengeArenaProvider)),
          data: (arena) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    _bestLabel(challenge, arena),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _Medals(challenge: challenge, arena: arena),
                  const SizedBox(height: 20),
                  _NextGoal(challenge: challenge, arena: arena),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _openAttempt(context, challenge),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Log attempt'),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Technique',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(challenge.technique),
                  const SizedBox(height: 24),
                  Text(
                    'Historical medals & verification',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (arena.medalsFor(challenge.id).isEmpty)
                    const Text(
                      'Your first medal will appear here with the result that earned it.',
                    ),
                  for (final m in arena.medalsFor(challenge.id))
                    _Evidence(record: m, unit: challenge.unit, arena: arena),
                  const SizedBox(height: 24),
                  Text(
                    'Attempt history',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (arena.historyFor(challenge.id).isEmpty)
                    const Text(
                      'Log an attempt or record this exercise in a workout to start your history.',
                    ),
                  for (final a in arena.historyFor(challenge.id))
                    _Evidence(record: a, unit: challenge.unit, arena: arena),
                ],
              ),
            ),
          ),
        ),
  );
}

class ChallengeAttemptScreen extends ConsumerStatefulWidget {
  const ChallengeAttemptScreen({super.key, required this.challenge});
  final ChallengeDefinition challenge;
  @override
  ConsumerState<ChallengeAttemptScreen> createState() =>
      _ChallengeAttemptState();
}

class _ChallengeAttemptState extends ConsumerState<ChallengeAttemptScreen> {
  final _actual = TextEditingController();
  final _inputFocus = FocusNode();
  bool _clean = false, _saving = false, _newBest = false;
  int? _savedValue;
  List<String> _earned = [];
  String? _error;
  int? get _value => int.tryParse(_actual.text);

  @override
  void dispose() {
    _actual.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  Future<void> _submit(ArenaSnapshot arena) async {
    final value = _value;
    if (value == null || value < 0 || !_clean || _saving) return;
    final oldBest = arena.bestFor(widget.challenge.id);
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final earned = await ref
          .read(challengeRepositoryProvider)
          .submit(widget.challenge, value, techniqueConfirmed: _clean);
      if (!mounted) return;
      setState(() {
        _savedValue = value;
        _earned = earned;
        _newBest = value > 0 && (oldBest == null || value > oldBest);
      });
    } catch (_) {
      if (mounted)
        setState(
          () => _error =
              'Could not save. Your input is still here; please retry.',
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _startAnother() {
    setState(() {
      _savedValue = null;
      _actual.clear();
      _clean = false;
      _error = null;
    });
    _inputFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.challenge;
    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      body: ref
          .watch(challengeArenaProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                _Retry(onRetry: () => ref.invalidate(challengeArenaProvider)),
            data: (arena) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_savedValue != null) ...[
                      _AttemptResult(
                        challenge: c,
                        value: _savedValue!,
                        newBest: _newBest,
                        earned: _earned,
                      ),
                      const SizedBox(height: 20),
                      _NextGoal(challenge: c, arena: arena),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _startAnother,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Log another attempt'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Done'),
                      ),
                    ] else ...[
                      Text(
                        'Log one clean set',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(_bestLabel(c, arena)),
                      const SizedBox(height: 16),
                      _Medals(challenge: c, arena: arena),
                      const SizedBox(height: 20),
                      Text(c.technique),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _actual,
                        focusNode: _inputFocus,
                        enabled: !_saving,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Actual ${c.unit} in one set',
                          hintText: '0',
                          helperMaxLines: 2,
                          errorText: _actual.text.isNotEmpty && _value == null
                              ? 'Enter a valid whole number.'
                              : null,
                          helperText: _value == null
                              ? 'Pending — enter your actual result, including 0.'
                              : 'Not saved yet',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _clean,
                        onChanged: _saving
                            ? null
                            : (v) => setState(() => _clean = v ?? false),
                        title: const Text(
                          'I used the technique above, without assistance.',
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: _saving || _value == null || !_clean
                            ? null
                            : () => _submit(arena),
                        icon: _saving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(_saving ? 'Saving…' : 'Save attempt'),
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
    );
  }
}

class _AttemptResult extends StatelessWidget {
  const _AttemptResult({
    required this.challenge,
    required this.value,
    required this.newBest,
    required this.earned,
  });
  final ChallengeDefinition challenge;
  final int value;
  final bool newBest;
  final List<String> earned;

  @override
  Widget build(BuildContext context) {
    final qualifying = [
      for (var tier = 0; tier < 3; tier++)
        if (value >= challenge.targets[tier]) tier,
    ];
    return Semantics(
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                earned.isEmpty
                    ? Icons.check_circle_outline
                    : Icons.emoji_events_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 36,
              ),
              const SizedBox(height: 12),
              const Text('Attempt saved'),
              const SizedBox(height: 8),
              Text(
                '$value ${challenge.unit}',
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (newBest) ...[
                const SizedBox(height: 8),
                Text(
                  'New Personal Best',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (earned.isNotEmpty) Text('New medals: ${earned.join(', ')}'),
              if (qualifying.isNotEmpty) ...[
                if (earned.isNotEmpty) const SizedBox(height: 10),
                if (earned.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text('Medal targets reached in this attempt'),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tier in qualifying)
                      _MedalBadge(tier: tier, earned: true),
                  ],
                ),
              ] else
                const Text(
                  'Result recorded. Every clean set helps you track your progress.',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Evidence extends StatelessWidget {
  const _Evidence({
    required this.record,
    required this.unit,
    required this.arena,
  });
  final ChallengeRecord record;
  final String unit;
  final ArenaSnapshot arena;

  @override
  Widget build(BuildContext context) {
    final proof = record.tier == null ? null : arena.evidenceFor(record);
    final current = record.tier == null ? record : arena.currentSource(record);
    final displayed = proof ?? current ?? record;
    final date = displayed.date;
    final subtitle =
        '${displayed.source}${displayed.setNumber == null ? '' : ' · Set ${displayed.setNumber}'}\n'
        '${date.day}/${date.month}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    void openWorkout() {
      Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => SessionDetailScreen(sessionId: displayed.sessionId!),
        ),
      );
    }

    if (record.tier == null) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
        title: Text(
          '${record.value} $unit${record.isValid ? '' : ' · Excluded'}',
        ),
        subtitle: Text(
          '$subtitle${record.isValid ? '' : '\nSource removed or no longer valid. Excluded from Personal Best.'}',
        ),
        trailing: record.sessionId == null
            ? null
            : const Icon(Icons.chevron_right_rounded),
        onTap: record.sessionId == null ? null : openWorkout,
      );
    }
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      leading: Icon(
        proof == null ? Icons.history_rounded : Icons.verified_outlined,
        color: proof == null
            ? Theme.of(context).colorScheme.onSurfaceVariant
            : _medalColor(context, record.tier!),
      ),
      title: Text(
        '${medalNames[record.tier!]} · ${proof == null ? 'Historical, unverified' : 'Verified · ${proof.value} $unit'}',
      ),
      subtitle: Text(subtitle),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      children: [
        Text(
          'Original award snapshot: ${record.value} $unit on '
          '${record.date.day}/${record.date.month}/${record.date.year} in ${record.source}. '
          'The target was ${record.threshold} $unit (goal version ${record.version}).',
        ),
        const SizedBox(height: 8),
        Text(
          proof != null
              ? 'Current valid proof: ${proof.value} $unit in one set.'
              : 'Medal retained in history. No current valid result verifies this award.',
        ),
        if (current != null && current.isValid && proof == null)
          Text('The corrected source result is ${current.value} $unit.'),
        if (displayed.sessionId != null)
          TextButton.icon(
            onPressed: openWorkout,
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: const Text('View source workout'),
          ),
      ],
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Could not load your challenges. Your saved results remain on this device.',
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
