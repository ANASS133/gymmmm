import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/level_loader.dart';
import '../data/level_models.dart';
import '../data/level_providers.dart';
import 'track_detail_screen.dart';

class LevelHubScreen extends ConsumerStatefulWidget {
  const LevelHubScreen({super.key});

  @override
  ConsumerState<LevelHubScreen> createState() => _LevelHubScreenState();
}

class _LevelHubScreenState extends ConsumerState<LevelHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mastery Tracks'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colors.primary,
          labelColor: colors.primary,
          unselectedLabelColor: colors.onSurfaceVariant,
          tabs: const [
            Tab(text: 'HOME (CALISTHENICS)'),
            Tab(text: 'GYM (WEIGHTS)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _TrackListView(trackIds: TrackIds.homeTracks),
          _TrackListView(trackIds: TrackIds.gymTracks),
        ],
      ),
    );
  }
}

class _TrackListView extends StatelessWidget {
  const _TrackListView({required this.trackIds});
  final List<String> trackIds;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [for (final trackId in trackIds) _TrackCard(trackId: trackId)],
    );
  }
}

class _TrackCard extends ConsumerWidget {
  const _TrackCard({required this.trackId});
  final String trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final defaultTitle = TrackIds.defaultName(trackId);
    final trackAsync = ref.watch(trackLoaderProvider(trackId));
    final progressList =
        ref.watch(trackProgressStreamProvider(trackId)).value ?? [];

    final passedCount = progressList.where((p) => p.isPassed).length;

    return trackAsync.when(
      loading: () => Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, _) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: ListTile(
          leading: const Icon(Icons.error_outline, color: Colors.redAccent),
          title: Text(defaultTitle),
          subtitle: Text('Error loading track: $e'),
        ),
      ),
      data: (loadResult) {
        final isConfigured = loadResult is TrackLoaded;
        final track = loadResult is TrackLoaded ? loadResult.track : null;
        final totalLevels = track?.levels.length ?? 80;
        final fraction = totalLevels > 0 ? passedCount / totalLevels : 0.0;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: isConfigured && passedCount > 0
                  ? colors.primary.withValues(alpha: 0.35)
                  : colors.outlineVariant.withValues(alpha: 0.2),
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TrackDetailScreen(trackId: trackId),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isConfigured
                              ? colors.primary.withValues(alpha: 0.15)
                              : colors.surfaceContainerHighest.withValues(
                                  alpha: 0.3,
                                ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isConfigured
                              ? Icons.military_tech_rounded
                              : Icons.code_off_rounded,
                          color: isConfigured
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              TrackIds.category(trackId).toUpperCase(),
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              track?.trackName ?? defaultTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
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
                          color: isConfigured
                              ? colors.primary.withValues(alpha: 0.15)
                              : colors.surfaceContainerHighest.withValues(
                                  alpha: 0.4,
                                ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isConfigured
                              ? '$passedCount/$totalLevels'
                              : 'NOT CONFIGURED',
                          style: TextStyle(
                            color: isConfigured
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (isConfigured) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 5,
                        backgroundColor: colors.surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$passedCount of $totalLevels levels completed',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'JSON level file not found. Ready to import "${LevelAssetLoader.assetPathForTrack(trackId)}".',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
