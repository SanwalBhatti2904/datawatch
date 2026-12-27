import 'package:flutter/material.dart';

/// DataWatch design tokens from DESIGN_SPEC.md.
///
/// Both themes use the same structure so every screen automatically
/// adapts to light/dark; only the palette changes.
abstract final class AppColors {
  // Dark theme palette (DESIGN_SPEC §3).
  static const darkBackground = Color(0xFF0B1220);
  static const darkSecondaryBackground = Color(0xFF111B2E);
  static const darkCard = Color(0xFF162338);
  static const darkDivider = Color(0xFF26364D);

  // Light theme palette.
  static const lightBackground = Color(0xFFF5F8FC);
  static const lightSecondaryBackground = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightDivider = Color(0xFFE2E8F0);

  // Accents (dark / light variants).
  static const accentDark = Color(0xFF22D3EE); // cyan
  static const accentLight = Color(0xFF0891B2);
  static const accentSecondaryDark = Color(0xFF14B8A6); // teal
  static const accentSecondaryLight = Color(0xFF0D9488);

  static const successDark = Color(0xFF22C55E);
  static const successLight = Color(0xFF16A34A);
  static const warningDark = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFD97706);
  static const errorDark = Color(0xFFEF4444);
  static const errorLight = Color(0xFFDC2626);

  static const downloadDark = Color(0xFF22D3EE);
  static const downloadLight = Color(0xFF0891B2);
  static const uploadDark = Color(0xFF14B8A6);
  static const uploadLight = Color(0xFF0D9488);
}

/// Semantic accessors resolved from the current [BuildContext].
extension AppColorContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get accent => isDark ? AppColors.accentDark : AppColors.accentLight;
  Color get accentSecondary =>
      isDark ? AppColors.accentSecondaryDark : AppColors.accentSecondaryLight;
  Color get success =>
      isDark ? AppColors.successDark : AppColors.successLight;
  Color get warning =>
      isDark ? AppColors.warningDark : AppColors.warningLight;
  Color get error => isDark ? AppColors.errorDark : AppColors.errorLight;
  Color get downloadColor =>
      isDark ? AppColors.downloadDark : AppColors.downloadLight;
  Color get uploadColor =>
      isDark ? AppColors.uploadDark : AppColors.uploadLight;
  Color get cardColor =>
      isDark ? AppColors.darkCard : AppColors.lightCard;
  Color get secondaryBackground =>
      isDark ? AppColors.darkSecondaryBackground : AppColors.lightSecondaryBackground;
  Color get dividerColor =>
      isDark ? AppColors.darkDivider : AppColors.lightDivider;
}
