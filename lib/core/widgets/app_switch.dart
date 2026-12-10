import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: AppConstants.stateAnimation,
      width: AppSizes.switchWidth,
      height: AppSizes.switchHeight,
      padding: EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: isOn ? palette.selected : palette.field,
        borderRadius: AppRadii.pillAll,
        border: isOn ? null : Border.all(color: palette.outline),
      ),
      child: AnimatedAlign(
        duration: AppConstants.stateAnimation,
        alignment: isOn
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: AppSizes.switchKnob,
          height: AppSizes.switchKnob,
          decoration: BoxDecoration(
              color: isOn ? palette.selectedText : AppColors.white,
              shape: BoxShape.circle),
        ),
      ),
    );
  }
}
