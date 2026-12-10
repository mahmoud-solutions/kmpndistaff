import 'package:flutter/widgets.dart';

enum AppSurface { light, dark }

class AppSurfaceScope extends InheritedWidget {
  const AppSurfaceScope(
      {super.key, required this.surface, required super.child});

  final AppSurface surface;

  static AppSurface of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSurfaceScope>()?.surface ??
      AppSurface.light;

  @override
  bool updateShouldNotify(AppSurfaceScope oldWidget) =>
      oldWidget.surface != surface;
}
