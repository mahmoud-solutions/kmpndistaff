import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppSmallPillButton extends StatelessWidget {
  const AppSmallPillButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isFilled = true,
    this.isOnCard = false,
    this.height,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isFilled;
  final bool isOnCard;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkSurface;
    final Color background;
    final Color foreground;
    final Color iconColor;
    if (isFilled) {
      background = isDark ? AppColors.lime : AppColors.ink;
      foreground = isDark ? AppColors.ink : AppColors.white;
      iconColor = isDark ? AppColors.ink : AppColors.lime;
    } else {
      background = isDark
          ? AppColors.white
          : (isOnCard ? AppColors.mist : AppColors.white);
      foreground = AppColors.ink;
      iconColor = AppColors.ink;
    }
    return AppPressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: Container(
          height: height ?? AppSizes.smallPill,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s16),
          alignment: Alignment.center,
          decoration:
              BoxDecoration(color: background, borderRadius: AppRadii.pillAll),
          child: AppIconLabel(
            label: label,
            icon: icon,
            style: AppTextStyles.labelStrong,
            color: foreground,
            iconColor: iconColor,
            iconSize: AppSizes.iconSmall,
            gap: Gap.w4,
          ),
        ),
      ),
    );
  }
}
