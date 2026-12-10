import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.statusChip,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      decoration: BoxDecoration(
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: palette.outline),
      ),
      child: AppIconLabel(
        label: label,
        icon: icon,
        style: AppTextStyles.label,
        color: palette.text,
        iconColor: palette.iconPlain,
        iconSize: AppSizes.iconSmall,
        gap: Gap.w4,
      ),
    );
  }
}
