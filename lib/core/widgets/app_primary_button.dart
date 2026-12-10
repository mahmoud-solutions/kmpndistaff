import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.isLoading = false});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDisabled = onPressed == null;
    return AppPressable(
      onTap: isLoading ? null : onPressed,
      semanticLabel: label,
      builder: (context, pressed) => AnimatedContainer(
        duration: AppConstants.pressAnimation,
        height: AppSizes.primaryButton,
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDisabled
              ? palette.disabled
              : pressed
                  ? palette.primaryButtonPressed
                  : palette.primaryButton,
          borderRadius: AppRadii.pillAll,
        ),
        child: isLoading
            ? SizedBox.square(
                dimension: AppSizes.iconInCircle,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: palette.primaryButtonIcon),
              )
            : AppIconLabel(
                label: label,
                icon: icon,
                style: AppTextStyles.button,
                color: isDisabled
                    ? palette.disabledText
                    : palette.primaryButtonText,
                iconColor: isDisabled
                    ? palette.disabledText
                    : palette.primaryButtonIcon,
              ),
      ),
    );
  }
}
