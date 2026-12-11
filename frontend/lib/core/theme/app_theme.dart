import 'package:material_ui/material_ui.dart';

/// Colours used to signal an active employee with more than five years of
/// service. Kept in one place so the list, detail and dashboard agree.
class HighlightPalette {
  const HighlightPalette({
    required this.background,
    required this.border,
    required this.foreground,
  });

  final Color background;
  final Color border;
  final Color foreground;

  static const HighlightPalette light = HighlightPalette(
    background: Color(0xFFE6F4E7),
    border: Color(0xFF2E7D32),
    foreground: Color(0xFF1B5E20),
  );

  static const HighlightPalette dark = HighlightPalette(
    background: Color(0xFF17301E),
    border: Color(0xFF66BB6A),
    foreground: Color(0xFFA5D6A7),
  );

  static HighlightPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF1B5E20);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF0F1410)
          : const Color(0xFFF3F6F1),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF121A13) : Colors.white,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1A231B) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF121A13) : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 2,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
