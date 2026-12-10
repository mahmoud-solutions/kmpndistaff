import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.isChecked});

  final bool isChecked;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: AppConstants.pressAnimation,
      width: AppSizes.checkbox,
      height: AppSizes.checkbox,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isChecked ? palette.selected : AppColors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.checkbox),
        border: isChecked ? null : Border.all(color: palette.outline, width: 2),
      ),
      child: isChecked
          ? Icon(AppIcons.check,
              size: AppSizes.iconSmall, color: palette.selectedText)
          : null,
    );
  }
}
