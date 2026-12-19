import 'package:material_ui/material_ui.dart';

/// Curated Material 3 accent color presets (no raw black/white base override).
class AppAccentOption {
  const AppAccentOption(this.name, this.color);

  final String name;
  final Color color;
}

class AppTheme {
  static const List<AppAccentOption> accentOptions = <AppAccentOption>[
    AppAccentOption('Indigo', Color(0xFF565B8C)),
    AppAccentOption('Crimson', Color(0xFFDC2626)),
    AppAccentOption('Emerald', Color(0xFF16A34A)),
    AppAccentOption('Amber', Color(0xFFD97706)),
    AppAccentOption('Violet', Color(0xFF7C3AED)),
    AppAccentOption('Ocean', Color(0xFF0284C7)),
    AppAccentOption('Soft Pink', Color(0xFFF48FB1)),
  ];

  static String accentNameFor(int colorValue) {
    for (final option in accentOptions) {
      if (option.color.toARGB32() == colorValue) {
        return option.name;
      }
    }
    return 'Indigo';
  }

  static ThemeData buildTheme({
    required Brightness brightness,
    required Color seedColor,
  }) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    final isDark = brightness == Brightness.dark;
    final colorScheme = isDark
        ? baseScheme.copyWith(
            surface: const Color(0xFF0E0E12),
            surfaceDim: const Color(0xFF0E0E12),
            surfaceBright: const Color(0xFF2B2B34),
            surfaceContainerLowest: const Color(0xFF000000),
            surfaceContainerLow: const Color(0xFF131318),
            surfaceContainer: const Color(0xFF191920),
            surfaceContainerHigh: const Color(0xFF1F1F26),
            surfaceContainerHighest: const Color(0xFF25252E),
            onSurface: const Color(0xFFE6E4F0),
            onSurfaceVariant: const Color(0xFFABAAB5),
            outline: const Color(0xFF75747F),
            outlineVariant: const Color(0xFF474750),
            tertiary: const Color(0xFFFF7574),
            onTertiary: const Color(0xFF4E0009),
            tertiaryContainer: const Color(0xFFFE5A5D),
            onTertiaryContainer: const Color(0xFF310004),
          )
        : baseScheme.copyWith(
            surface: const Color(0xFFFBF8FE),
            surfaceDim: const Color(0xFFDAD9E4),
            surfaceBright: const Color(0xFFFBF8FE),
            surfaceContainerLowest: const Color(0xFFFFFFFF),
            surfaceContainerLow: const Color(0xFFF5F2FB),
            surfaceContainer: const Color(0xFFEFECF6),
            surfaceContainerHigh: const Color(0xFFE9E7F1),
            surfaceContainerHighest: const Color(0xFFE3E1ED),
            onSurface: const Color(0xFF31323B),
            onSurfaceVariant: const Color(0xFF5E5E68),
            outline: const Color(0xFF7A7A84),
            outlineVariant: const Color(0xFFB2B1BC),
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.8),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.secondaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
      ),
    );
  }
}
