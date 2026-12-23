import 'package:flutter/widgets.dart';

import 'app_colors.dart';

class AppPalette {
  const AppPalette({required this.isDark});

  final bool isDark;

  Color get background => isDark ? AppColors.ink : AppColors.page;
  Color get card => isDark ? AppColors.charcoal : AppColors.white;
  Color get sheet => isDark ? AppColors.smoke : AppColors.white; //
  Color get circle => isDark ? AppColors.graphite : AppColors.mist;
  Color get circleOnPage => isDark ? AppColors.graphite : AppColors.white;
  Color get icon => isDark ? AppColors.lime : AppColors.ink;
  Color get iconPlain => isDark ? AppColors.snow : AppColors.ink; //
  Color get text => isDark ? AppColors.snow : AppColors.ink; //
  Color get textSecondary => isDark ? AppColors.grey300 : AppColors.grey600; //
  Color get outline => isDark ? AppColors.edge : AppColors.line; //
  Color get pressed => isDark ? AppColors.graphite : AppColors.line;
  Color get field => isDark ? AppColors.graphite : AppColors.mist;
  Color get fieldFocused => isDark ? AppColors.charcoal : AppColors.white;
  Color get fieldRing => isDark ? AppColors.white : AppColors.ink;
  Color get chip => isDark ? AppColors.graphite : AppColors.white;
  Color get chipOnCard => isDark ? AppColors.graphite : AppColors.mist;
  Color get tabBar => isDark ? AppColors.charcoal : AppColors.ink;
  Color get primaryButton => isDark ? AppColors.lime : AppColors.ink; //
  Color get primaryButtonPressed =>
      isDark ? AppColors.limePressed : AppColors.charcoal; //
  Color get primaryButtonText => isDark ? AppColors.ink : AppColors.white;
  Color get primaryButtonIcon => isDark ? AppColors.ink : AppColors.lime;
  Color get disabled => isDark ? AppColors.graphite : AppColors.mist;
  Color get disabledText => isDark ? AppColors.grey300 : AppColors.grey600; //
  Color get secondaryButton => isDark ? AppColors.graphite : AppColors.white;
  Color get secondaryButtonOnCard =>
      isDark ? AppColors.graphite : AppColors.mist;
  Color get selected => isDark ? AppColors.lime : AppColors.ink;
  Color get inkCard => isDark ? AppColors.charcoal : AppColors.ink;
  Color get selectedText => isDark ? AppColors.ink : AppColors.lime;
  BoxBorder? get cardBorder => isDark //
      ? Border.all(color: AppColors.edge, width: 1.5) //
      : null; //
  BoxBorder? get circleBorder => isDark //
      ? Border.all(color: AppColors.edgeStrong) //
      : null; //
}
