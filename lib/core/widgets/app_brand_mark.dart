import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';

class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.brandMark,
      height: AppSizes.brandMark,
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(color: AppColors.lime, shape: BoxShape.circle),
      child: Icon(AppIcons.building2,
          size: AppSizes.brandIcon, color: AppColors.ink),
    );
  }
}
