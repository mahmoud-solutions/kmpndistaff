import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_icon_label.dart';
import '../../../../../core/widgets/app_pressable.dart';

class GateHomeQuickActionPillWidget extends StatelessWidget {
  const GateHomeQuickActionPillWidget({
    super.key,
    required this.icon,
    required this.label,
    this.isDisabled = false,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isDisabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: isDisabled ? null : (onPressed ?? () {}),
      semanticLabel: label,
      builder: (context, pressed) => Container(
        height: AppSizes.primaryButton,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s8),
        decoration: BoxDecoration(
            border: palette.circleBorder, //
            color: pressed ? palette.pressed : palette.circle,
            borderRadius: AppRadii.pillAll),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AppIconLabel(
            label: label,
            icon: icon,
            style: AppTextStyles.labelStrong,
            color: isDisabled ? palette.disabledText : palette.text,
          ),
        ),
      ),
    );
  }
}
