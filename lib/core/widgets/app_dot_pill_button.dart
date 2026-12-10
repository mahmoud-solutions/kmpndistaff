import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_pressable.dart';

class AppDotPillButton extends StatelessWidget {
  const AppDotPillButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: Container(
          height: AppSizes.roundButton,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s16),
          decoration: BoxDecoration(
              color: palette.selected, borderRadius: AppRadii.pillAll),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.unreadDot,
                height: AppSizes.unreadDot,
                decoration: BoxDecoration(
                  color: palette.isDark ? AppColors.ink : AppColors.lime,
                  shape: BoxShape.circle,
                ),
              ),
              Gap.w8,
              Text(label,
                  style: AppTextStyles.labelStrong
                      .tint(palette.isDark ? AppColors.ink : AppColors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
