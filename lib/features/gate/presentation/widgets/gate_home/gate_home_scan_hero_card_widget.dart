import 'package:flutter/widgets.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_pressable.dart';
import 'gate_home_scan_hero_arrow_widget.dart';
import 'gate_home_scan_hero_icon_widget.dart';

class GateHomeScanHeroCardWidget extends StatelessWidget {
  const GateHomeScanHeroCardWidget({
    super.key,
    required this.title,
    required this.line,
    this.isDisabled = false,
    this.onTap,
  });

  final String title;
  final String line;
  final bool isDisabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = isDisabled ? palette.disabledText : AppColors.white;
    return AppPressable(
      onTap: isDisabled ? null : onTap,
      semanticLabel: title,
      builder: (context, pressed) => AnimatedContainer(
        duration: AppConstants.pressAnimation,
        height: AppSizes.scanHero,
        padding: EdgeInsets.all(AppSpace.s20),
        decoration: BoxDecoration(
          color: isDisabled
              ? palette.disabled
              : (pressed ? AppColors.charcoal : AppColors.ink),
          borderRadius: AppRadii.cardAll,
        ),
        child: Row(
          children: [
            GateHomeScanHeroIconWidget(isDisabled: isDisabled),
            Gap.w16,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.title.tint(foreground)),
                  Text(
                    line,
                    style: AppTextStyles.secondary.tint(
                        isDisabled ? palette.disabledText : AppColors.grey400),
                  ),
                ],
              ),
            ),
            if (!isDisabled) ...[Gap.w12, const GateHomeScanHeroArrowWidget()],
          ],
        ),
      ),
    );
  }
}
