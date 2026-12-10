import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';

class AppSheetGrabber extends StatelessWidget {
  const AppSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSpace.s40,
        height: AppSpace.s4,
        decoration: BoxDecoration(
            color: context.palette.outline, borderRadius: AppRadii.pillAll),
      ),
    );
  }
}
