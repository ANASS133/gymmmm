import 'package:material_ui/material_ui.dart';

abstract final class ForgeTheme {
  static const lime = Color(0xFFC5F74F);
  static const lightPrimary = Color(0xFF3E6B00);
  static const background = Color(0xFF0B0D0A);
  static const surface = Color(0xFF171A15);
  static const blackBackground = Color(0xFF000000);
  static const blackSurface = Color(0xFF10110F);
  static const lightBackground = Color(0xFFF5F7F0);
  static const lightSurface = Color(0xFFFFFFFF);

  static ThemeData get light => _buildLight();
  static ThemeData get dark => _buildDark(background, surface);
  static ThemeData get black => _buildDark(blackBackground, blackSurface);

  /// Adaptive card/panel background for custom containers across light & dark themes.
  static Color panelColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF141712)
      : lightSurface;

  /// Adaptive recessed tile/input container background across light & dark themes.
  static Color recessedColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF0E110D)
      : const Color(0xFFECEFE4);

  static ThemeData _buildLight() {
    final colors = ColorScheme.fromSeed(
      seedColor: lightPrimary,
      brightness: Brightness.light,
      primary: lightPrimary,
      onPrimary: Colors.white,
      surface: lightSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colors,
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        foregroundColor: Color(0xFF151910),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurface,
        indicatorColor: lime.withValues(alpha: 0.45),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: lightBackground,
        indicatorColor: lime.withValues(alpha: 0.45),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textTheme: ThemeData.light().textTheme.apply(
        bodyColor: const Color(0xFF151910),
        displayColor: const Color(0xFF151910),
      ),
    );
  }

  static ThemeData _buildDark(Color backgroundColor, Color surfaceColor) {
    final colors = ColorScheme.fromSeed(
      seedColor: lime,
      brightness: Brightness.dark,
      primary: lime,
      onPrimary: backgroundColor,
      surface: surfaceColor,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colors,
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: lime.withValues(alpha: 0.16),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: backgroundColor,
        indicatorColor: lime.withValues(alpha: 0.16),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textTheme: ThemeData.dark().textTheme.apply(
        bodyColor: const Color(0xFFF0F2EA),
        displayColor: const Color(0xFFF0F2EA),
      ),
    );
  }
}
