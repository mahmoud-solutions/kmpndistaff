import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';

class AppCameraStatusChip extends StatelessWidget {
  const AppCameraStatusChip(
      {super.key, required this.isLive, required this.label});

  final bool isLive;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.statusChip,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: AppColors.graphite),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          isLive
              ? Container(
                  width: AppSizes.unreadDot,
                  height: AppSizes.unreadDot,
                  decoration: const BoxDecoration(
                      color: AppColors.lime, shape: BoxShape.circle),
                )
              : Icon(AppIcons.videoOff,
                  size: AppSizes.iconSmall, color: AppColors.white),
          Gap.w8,
          Text(label, style: AppTextStyles.label.tint(AppColors.white)),
        ],
      ),
    );
  }
}
