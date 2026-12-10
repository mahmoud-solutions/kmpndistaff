import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';

class GatePatrolTargetWidget extends StatelessWidget {
  const GatePatrolTargetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.patrolOuterRing,
      height: AppSizes.patrolOuterRing,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.graphite, width: AppSizes.hairline),
      ),
      child: Container(
        width: AppSizes.patrolInnerRing,
        height: AppSizes.patrolInnerRing,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border:
              Border.all(color: AppColors.graphite, width: AppSizes.hairline),
        ),
        child: Container(
          width: AppSizes.patrolTarget,
          height: AppSizes.patrolTarget,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
              color: AppColors.charcoal, shape: BoxShape.circle),
          child: Icon(AppIcons.nfc,
              size: AppSizes.takeoverIcon, color: AppColors.lime),
        ),
      ),
    );
  }
}
