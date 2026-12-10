import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../widgets/app_surface_scope.dart';

extension AppContextX on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  bool get isDarkSurface =>
      isDarkMode || AppSurfaceScope.of(this) == AppSurface.dark;

  AppPalette get palette => AppPalette(isDark: isDarkSurface);

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
