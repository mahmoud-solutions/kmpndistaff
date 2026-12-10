import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: isDark ? AppColors.ink : AppColors.page,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: isDark ? AppColors.white : AppColors.ink,
        onPrimary: isDark ? AppColors.ink : AppColors.white,
        secondary: AppColors.lime,
        onSecondary: AppColors.ink,
        surface: isDark ? AppColors.charcoal : AppColors.white,
        onSurface: isDark ? AppColors.white : AppColors.ink,
        error: isDark ? AppColors.white : AppColors.ink,
        onError: isDark ? AppColors.ink : AppColors.white,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: AppColors.transparent,
      splashColor: AppColors.transparent,
      dividerColor: AppColors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: isDark ? AppColors.white : AppColors.ink,
        selectionColor: isDark ? AppColors.graphite : AppColors.line,
        selectionHandleColor: isDark ? AppColors.white : AppColors.ink,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: AppTextStyles.fontFamily,
        bodyColor: isDark ? AppColors.white : AppColors.ink,
        displayColor: isDark ? AppColors.white : AppColors.ink,
      ),
    );
  }
}
