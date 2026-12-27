import 'package:flutter/material.dart';

import 'colors.dart';

/// Builds the light and dark [ThemeData] for DataWatch (DESIGN_SPEC §2–4).
///
/// Typography uses the default sans-serif stack with Inter preferred when
/// bundled; tabular figures are applied for metrics via [numFontFeature].
class AppTheme {
  static const _fontFamily = 'Inter';

  static const List<String> _fontFallbacks = [
    _fontFamily,
    'Roboto',
    'sans-serif',
  ];

  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData light() => _base(Brightness.light);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: isDark ? AppColors.accentDark : AppColors.accentLight,
      brightness: brightness,
      surface: isDark ? AppColors.darkCard : AppColors.lightCard,
    );

    final textTheme = TextTheme(
      displaySmall: _style(
        fontWeight: FontWeight.w700,
        fontSize: 34,
      ),
      headlineMedium: _style(
        fontWeight: FontWeight.w600,
        fontSize: 24,
      ),
      headlineSmall: _style(
        fontWeight: FontWeight.w600,
        fontSize: 20,
      ),
      titleLarge: _style(
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
      titleMedium: _style(
        fontWeight: FontWeight.w500,
        fontSize: 16,
      ),
      titleSmall: _style(
        fontWeight: FontWeight.w500,
        fontSize: 14,
      ),
      bodyLarge: _style(fontWeight: FontWeight.w400, fontSize: 16),
      bodyMedium: _style(fontWeight: FontWeight.w400, fontSize: 14),
      bodySmall: _style(fontWeight: FontWeight.w400, fontSize: 12),
      labelLarge: _style(fontWeight: FontWeight.w500, fontSize: 14),
      labelMedium: _style(fontWeight: FontWeight.w500, fontSize: 12),
      labelSmall: _style(fontWeight: FontWeight.w400, fontSize: 11),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      canvasColor:
          isDark ? AppColors.darkSecondaryBackground : AppColors.lightSecondaryBackground,
      dividerColor:
          isDark ? AppColors.darkDivider : AppColors.lightDivider,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallbacks,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? AppColors.darkBackground : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
            width: 1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (isDark ? AppColors.darkBackground : Colors.white)
              : null,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }

  static TextStyle _style({required FontWeight fontWeight, required double fontSize}) =>
      TextStyle(
        fontFamily: _fontFamily,
        fontFamilyFallback: _fontFallbacks,
        fontWeight: fontWeight,
        fontSize: fontSize,
        color: null,
        height: 1.25,
      );
}

/// Text style helpers applying tabular numerals for metrics
/// (DESIGN_SPEC §4 "tabular numerals for network speeds").
extension MetricText on TextTheme {
  TextStyle get metricNumber => (displaySmall ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get metricNumberSmall =>
      (headlineMedium ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
