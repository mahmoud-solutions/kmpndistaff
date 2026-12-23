import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.isOnCard = false,
    this.icon,
    this.isOutlined = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isOnCard;
  final IconData? icon;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = isSelected
        ? palette.selected
        : isOutlined
            ? palette.card
            : (isOnCard ? palette.chipOnCard : palette.chip);
    final foreground = isSelected ? palette.selectedText : palette.text;
    return AppPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: Container(
          height: AppSizes.chip,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadii.pillAll,
            border: isOutlined && !isSelected
                ? Border.all(color: palette.outline, width: AppSizes.hairline)
                : null,
          ),
          child: FittedBox( //
            fit: BoxFit.scaleDown, //
            child: AppIconLabel( //
              label: label, //
              icon: icon, //
              style: //
                  isSelected ? AppTextStyles.labelStrong : AppTextStyles.label, //
              color: foreground, //
              iconSize: AppSizes.iconSmall, //
              gap: Gap.w4, //
            ), //
          ), //
        ),
      ),
    );
  }
}
