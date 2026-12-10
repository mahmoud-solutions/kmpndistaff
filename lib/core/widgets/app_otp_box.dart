import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppOtpBox extends StatelessWidget {
  const AppOtpBox({
    super.key,
    required this.digit,
    required this.isFocused,
    this.width,
    this.height,
  });

  final String digit;
  final bool isFocused;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final boxWidth = width ?? AppSizes.otpBox;
    final boxHeight = height ?? AppSizes.otpBox;
    final isCompact = boxWidth < AppSizes.otpBox;
    final radius = isCompact
        ? BorderRadius.circular(AppRadii.tile * (boxWidth / AppSizes.otpBox))
        : AppRadii.tileAll;
    final textStyle =
        isCompact ? AppTextStyles.factNumber : AppTextStyles.bigNumber;
    return AnimatedContainer(
      duration: AppConstants.pressAnimation,
      width: boxWidth,
      height: boxHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFocused ? palette.fieldFocused : palette.field,
        borderRadius: radius,
        border: Border.all(
            color: isFocused ? palette.fieldRing : AppColors.transparent,
            width: 2),
      ),
      child: isFocused && digit.isEmpty
          ? Container(
              width: AppSizes.otpCursorWidth,
              height: AppSizes.otpCursorHeight,
              color: palette.fieldRing)
          : Text(digit, style: textStyle.tint(palette.text)),
    );
  }
}
