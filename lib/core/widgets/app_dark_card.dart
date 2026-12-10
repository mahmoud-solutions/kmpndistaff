import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import 'app_surface_scope.dart';

class AppDarkCard extends StatelessWidget {
  const AppDarkCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceScope(
      surface: AppSurface.dark,
      child: Container(
        padding: padding ?? EdgeInsets.all(AppSpace.s20),
        decoration: BoxDecoration(
          color: context.isDarkMode ? AppColors.charcoal : AppColors.ink,
          borderRadius: AppRadii.cardAll,
        ),
        child: child,
      ),
    );
  }
}
