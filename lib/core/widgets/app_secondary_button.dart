import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.isOnCard = false,
      this.height});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isOnCard;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => AnimatedContainer(
        duration: AppConstants.pressAnimation,
        height: height ?? AppSizes.primaryButton,
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: context.palette.cardBorder, //
          color: pressed
              ? palette.pressed
              : isOnCard
                  ? palette.secondaryButtonOnCard
                  : palette.secondaryButton,
          borderRadius: AppRadii.pillAll,
        ),
        child: AppIconLabel(
            label: label,
            icon: icon,
            style: AppTextStyles.button,
            color: palette.text),
      ),
    );
  }
}
