import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_surface_scope.dart';

class AppTopSheet extends StatelessWidget {
  const AppTopSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return AppSurfaceScope(
      surface: AppSurfaceScope.of(context), //
      child: Builder(
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: context.isDarkSurface
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Container(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpace.s16,
              topInset + AppSizes.backRowTop,
              AppSpace.s16,
              AppSpace.s20,
            ),
            decoration: BoxDecoration(
                border: context.palette.cardBorder, //
                color: context.palette.sheet,
                borderRadius: AppRadii.topSheetBottom),
            child: child,
          ),
        ),
      ),
    );
  }
}
