import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_sheet_grabber.dart';
import 'app_surface_scope.dart';

class AppFloatingSheetFrame extends StatelessWidget {
  const AppFloatingSheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom +
        MediaQuery.viewInsetsOf(context).bottom;
    return AppSurfaceScope(
      surface: AppSurface.light,
      child: Builder(
        builder: (context) => Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
              AppSpace.s16, 0, AppSpace.s16, AppSpace.s24 + bottomInset),
          child: Container(
            padding: EdgeInsetsDirectional.fromSTEB(
                AppSpace.s24, AppSpace.s8, AppSpace.s24, AppSpace.s24),
            decoration: BoxDecoration(
                border: context.palette.cardBorder, //
                color: context.palette.sheet, borderRadius: AppRadii.sheetAll),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppSheetGrabber(),
                Gap.h16,
                Flexible(child: SingleChildScrollView(child: child)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
