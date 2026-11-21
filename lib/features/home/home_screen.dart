import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/database_providers.dart';
import '../levels/presentation/level_hub_screen.dart';
import '../program/presentation/exercise_library_screen.dart';
import '../program/presentation/weekly_schedule.dart';
import '../workout/presentation/workout_launcher.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(completedSessionsProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text(
          'TRAINING / OVERVIEW',
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Make your\nnext rep count.',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 18),
        _Panel(
          title: 'Daily schedule & workout',
          icon: Icons.fitness_center_rounded,
          trailing: PopupMenuButton<String>(
            tooltip: 'Manage schedule, templates & exercise library',
            icon: const Icon(Icons.more_horiz_rounded, size: 20),
            onSelected: (action) {
              switch (action) {
                case 'schedule':
                  showProgramManagementSheet(context);
                case 'library':
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ExerciseLibraryScreen(),
                    ),
                  );
                case 'tracks':
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LevelHubScreen(),
                    ),
                  );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'schedule',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.calendar_view_week_rounded, size: 18),
                  title: Text('Schedule & Workout Templates'),
                ),
              ),
              PopupMenuItem(
                value: 'library',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.fitness_center_rounded, size: 18),
                  title: Text('Exercise Library & Custom Exercises'),
                ),
              ),
              PopupMenuItem(
                value: 'tracks',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.military_tech_rounded, size: 18),
                  title: Text('Mastery Tracks (400 Levels)'),
                ),
              ),
            ],
          ),
          child: const WorkoutLauncher(),
        ),
        const SizedBox(height: 14),
        _Panel(
          title: 'Mastery Tracks (400 Levels)',
          icon: Icons.military_tech_outlined,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '5 tracks • 80 sequential levels each across Home & Gym.',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LevelHubScreen()),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Tracks'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _Panel(
                title: 'This week',
                icon: Icons.done_all_rounded,
                child: sessions.when(
                  data: (items) => Text(
                    '${items.where((s) => !s.completedAt!.isBefore(weekStart) && s.completedAt!.isBefore(weekEnd)).length} sessions',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  loading: () => const Text('...'),
                  error: (_, _) => const Text('0 sessions'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Panel(
                title: 'Last workout',
                icon: Icons.history_rounded,
                child: sessions.when(
                  data: (items) => Text(
                    items.isEmpty ? 'None yet' : items.first.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  loading: () => const Text('...'),
                  error: (_, _) => const Text('Unavailable'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}
