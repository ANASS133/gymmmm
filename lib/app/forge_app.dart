import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/forge_theme.dart';
import '../features/profile/data/profile_providers.dart';
import '../features/profile/data/profile_repository.dart';
import 'navigation/app_shell.dart';

class ForgeApp extends ConsumerWidget {
  const ForgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(profileSettingsProvider).asData?.value;
    final pref = settings?.theme ?? ForgeThemePreference.dark;
    final isLight = pref == ForgeThemePreference.light;
    final darkTheme = pref == ForgeThemePreference.black
        ? ForgeTheme.black
        : ForgeTheme.dark;
    return MaterialApp(
      title: 'FORGE',
      debugShowCheckedModeBanner: false,
      theme: ForgeTheme.light,
      darkTheme: darkTheme,
      themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
      home: const AppShell(),
    );
  }
}
