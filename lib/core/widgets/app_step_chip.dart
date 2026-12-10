import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_step_data.dart';

class AppStepChip extends StatelessWidget {
  const AppStepChip({super.key, required this.step});

  final AppStepData step;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.statusChip,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      decoration: BoxDecoration(
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: AppColors.graphite),
      ),
      child: AppIconLabel(
        label: step.label,
        icon: step.isDone ? AppIcons.check : AppIcons.circleDashed,
        style: AppTextStyles.label,
        color: AppColors.white,
        iconColor: step.isDone ? AppColors.lime : AppColors.grey400,
        iconSize: AppSizes.iconSmall,
        gap: Gap.w4,
      ),
    );
  }
}
