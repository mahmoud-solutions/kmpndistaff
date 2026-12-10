import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_palette.dart';
import 'app_surface_scope.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.surface = AppSurface.light,
    this.backRow,
    this.pinned,
    this.hasTabBar = false,
    this.isScrollable = true,
    this.extendsBehindStatusBar = false,
  });

  final Widget body;
  final AppSurface surface;
  final Widget? backRow;
  final Widget? pinned;
  final bool hasTabBar;
  final bool isScrollable;
  final bool extendsBehindStatusBar;

  @override
  Widget build(BuildContext context) {
    final isDark = surface == AppSurface.dark || context.isDarkMode;
    final palette = AppPalette(isDark: isDark);
    final bottomReserve = hasTabBar ? AppSizes.tabBarBand : AppSpace.s32;
    final content = isScrollable
        ? SingleChildScrollView(
            padding: EdgeInsets.only(
                top: backRow != null ? AppSizes.contentTopUnderBackRow : 0,
                bottom: bottomReserve),
            child: body,
          )
        : body;
    return AppSurfaceScope(
      surface: surface,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            top: !extendsBehindStatusBar,
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (backRow != null) backRow!,
                Expanded(child: content),
                if (pinned != null) pinned!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
