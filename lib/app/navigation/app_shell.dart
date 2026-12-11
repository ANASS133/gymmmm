import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_providers.dart';
import '../../core/widgets/empty_state.dart';
import '../../features/home/home_screen.dart';
import '../../features/levels/presentation/level_hub_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/program/presentation/exercise_library_screen.dart';
import '../../features/program/presentation/weekly_schedule.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/profile/data/profile_providers.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/profile_screen.dart';

final navigationProvider = NotifierProvider<NavigationController, int>(
  NavigationController.new,
);

class NavigationController extends Notifier<int> {
  @override
  int build() => 0;
  void select(int index) {
    if (index >= 0 && index < 4) state = index;
  }
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _destinations = [
    (label: 'Home', icon: Icons.grid_view_rounded),
    (label: 'Progress', icon: Icons.show_chart_rounded),
    (label: 'History', icon: Icons.calendar_month_rounded),
    (label: 'Profile', icon: Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rawIndex = ref.watch(navigationProvider);
    final index = rawIndex.clamp(0, _destinations.length - 1);
    final ready = ref.watch(databaseReadyProvider);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    void select(int value) =>
        ref.read(navigationProvider.notifier).select(value);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                'assets/logo/forge_logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'FORGE',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 4),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Program, Templates & Exercise Library',
            icon: const Icon(Icons.tune_rounded, size: 20),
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
                  title: Text('Exercise Library'),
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
          IconButton(
            tooltip: 'Mastery Tracks (400 Levels)',
            icon: const Icon(Icons.military_tech_outlined, size: 20),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LevelHubScreen()),
            ),
          ),
          Consumer(
            builder: (context, ref, _) {
              final isLight =
                  Theme.of(context).brightness == Brightness.light;
              return IconButton(
                tooltip: isLight
                    ? 'Switch to dark mode'
                    : 'Switch to light mode',
                icon: Icon(
                  isLight
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  size: 20,
                ),
                onPressed: () {
                  final current =
                      ref.read(profileSettingsProvider).asData?.value.theme ??
                      ForgeThemePreference.dark;
                  final next = current == ForgeThemePreference.light
                      ? 'dark'
                      : 'light';
                  ref.read(profileRepositoryProvider).saveSetting('theme', next);
                },
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              children: [
                Icon(
                  Icons.offline_bolt_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 6),
                const Text(
                  'LOCAL',
                  style: TextStyle(fontSize: 11, letterSpacing: 2),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: index,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: select,
                destinations: [
                  for (final item in _destinations)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      label: Text(item.label),
                    ),
                ],
              ),
            Expanded(
              child: ready.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => EmptyState(
                  icon: Icons.storage_rounded,
                  title: 'Unable to open local storage',
                  message: 'Your training data could not be loaded. Try opening it again.',
                  action: FilledButton(
                    onPressed: () => ref.invalidate(databaseReadyProvider),
                    child: const Text('Retry'),
                  ),
                ),
                data: (_) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: IndexedStack(
                      index: index,
                      children: const [
                        HomeScreen(),
                        ProgressScreen(),
                        HistoryScreen(),
                        ProfileScreen(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: select,
              destinations: [
                for (final item in _destinations)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    label: item.label,
                  ),
              ],
            ),
    );
  }
}
