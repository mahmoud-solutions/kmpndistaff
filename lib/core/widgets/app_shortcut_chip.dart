import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppShortcutChip extends StatelessWidget {
  const AppShortcutChip(
      {super.key, required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
              border: context.palette.cardBorder, //
              color: palette.chip, borderRadius: AppRadii.pillAll),
          child: AppIconLabel(
            label: label,
            icon: icon,
            style: AppTextStyles.label,
            color: palette.text,
            iconColor: palette.icon,
            iconSize: AppSizes.iconInCircle,
            gap: Gap.w8,
          ),
        ),
      ),
    );
  }
}
