import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';

class GateHomeScanHeroIconWidget extends StatelessWidget {
  const GateHomeScanHeroIconWidget({super.key, required this.isDisabled});

  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: AppSizes.heroCircle,
      height: AppSizes.heroCircle,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: isDisabled ? palette.circleOnPage : AppColors.lime,
          shape: BoxShape.circle),
      child: Icon(
        AppIcons.scanLine,
        size: AppSizes.iconLarge,
        color: isDisabled ? palette.disabledText : AppColors.ink,
      ),
    );
  }
}
