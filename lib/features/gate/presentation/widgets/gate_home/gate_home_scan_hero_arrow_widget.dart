import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';

class GateHomeScanHeroArrowWidget extends StatelessWidget {
  const GateHomeScanHeroArrowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.cardButton,
      height: AppSizes.cardButton,
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(color: AppColors.lime, shape: BoxShape.circle),
      child: Icon(shortcutArrowIcon(context),
          size: AppSizes.icon, color: AppColors.ink),
    );
  }
}
