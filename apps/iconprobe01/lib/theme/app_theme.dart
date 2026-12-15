import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF1F5B4A);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFF9BDAC5) : const Color(0xFF1F5B4A),
      onPrimary: isDark ? const Color(0xFF06301F) : const Color(0xFFFFFFFF),
      primaryContainer:
          isDark ? const Color(0xFF164639) : const Color(0xFFD3E9E0),
      onPrimaryContainer:
          isDark ? const Color(0xFFC4EFDF) : const Color(0xFF0C3A2D),
      secondary: isDark ? const Color(0xFFF0B97B) : const Color(0xFF9A5B1E),
      onSecondary: isDark ? const Color(0xFF3A2200) : const Color(0xFFFFFFFF),
      surface: isDark ? const Color(0xFF1D1C18) : const Color(0xFFFFFDF8),
      onSurface: isDark ? const Color(0xFFEDE8DE) : const Color(0xFF1C1B18),
      surfaceContainerLowest:
          isDark ? const Color(0xFF0D0D0C) : const Color(0xFFFFFFFF),
      surfaceContainerLow:
          isDark ? const Color(0xFF181713) : const Color(0xFFFCF8F0),
      surfaceContainer:
          isDark ? const Color(0xFF22211C) : const Color(0xFFF3EEE4),
      surfaceContainerHigh:
          isDark ? const Color(0xFF2B2A24) : const Color(0xFFEDE7DB),
      surfaceContainerHighest:
          isDark ? const Color(0xFF36342D) : const Color(0xFFE5DED0),
      surfaceTint: Colors.transparent,
      outline: isDark ? const Color(0xFF6F6B61) : const Color(0xFF8C877B),
      outlineVariant: isDark ? const Color(0xFF3B3931) : const Color(0xFFDDD6C7),
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
      onError: isDark ? const Color(0xFF690005) : const Color(0xFFFFFFFF),
      inverseSurface:
          isDark ? const Color(0xFFEDE8DE) : const Color(0xFF2E2C27),
      onInverseSurface:
          isDark ? const Color(0xFF2E2C27) : const Color(0xFFF6F1E7),
      inversePrimary: isDark ? const Color(0xFF1F5B4A) : const Color(0xFF9BDAC5),
    );

    final Color background =
        isDark ? const Color(0xFF121211) : const Color(0xFFF7F3EB);
    final Color muted =
        isDark ? const Color(0xFFB3AEA3) : const Color(0xFF5C584F);
    final TextTheme textTheme = _textTheme(scheme.onSurface, muted);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurface,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
          foregroundColor: scheme.primary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: muted.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  static TextTheme _textTheme(Color strong, Color muted) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        height: 1.12,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: strong,
      ),
      headlineSmall: TextStyle(
        fontSize: 25,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: strong,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: strong,
      ),
      titleMedium: TextStyle(
        fontSize: 16.5,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: strong,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: strong,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: strong,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: muted,
      ),
    );
  }
}
