import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_camera_status_chip.dart';

class AppCameraTile extends StatelessWidget {
  const AppCameraTile({
    super.key,
    required this.isLive,
    required this.statusLabel,
    this.height,
    this.isLarge = false,
    this.hint,
  });

  final bool isLive;
  final String statusLabel;
  final double? height;
  final bool isLarge;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? AppSizes.cameraTile,
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: isLarge ? AppRadii.sheetAll : AppRadii.tileAll,
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isLive ? AppIcons.cctv : AppIcons.videoOff,
                    size: AppSizes.iconLarge, color: AppColors.grey400),
                if (hint != null) ...[
                  Gap.h8,
                  Text(hint!,
                      style: AppTextStyles.secondary.tint(AppColors.grey400))
                ],
              ],
            ),
          ),
          PositionedDirectional(
            top: AppSpace.s12,
            start: AppSpace.s12,
            child: AppCameraStatusChip(isLive: isLive, label: statusLabel),
          ),
        ],
      ),
    );
  }
}
