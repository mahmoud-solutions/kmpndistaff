import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppCardPillButton extends StatelessWidget {
  const AppCardPillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onPressed,
    this.isIconAfterLabel = false,
    this.borderColor, //
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onPressed;
  final bool isIconAfterLabel;
  final Color? borderColor; //

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: Container(
          height: AppSizes.cardButton,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s8),
          decoration: BoxDecoration( //
              color: backgroundColor, //
              border: borderColor == null //
                  ? null //
                  : Border.all(color: borderColor!, width: 1.5), //
              borderRadius: AppRadii.pillAll), //
          child: AppIconLabel(
            label: label,
            icon: icon,
            style: AppTextStyles.labelStrong,
            color: foregroundColor,
            isIconAfterLabel: isIconAfterLabel,
          ),
        ),
      ),
    );
  }
}
