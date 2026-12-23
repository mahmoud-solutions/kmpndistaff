import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';

class AppDocumentRow extends StatelessWidget {
  const AppDocumentRow({
    super.key,
    required this.icon,
    required this.name,
    required this.status,
    required this.isAttached,
    required this.viewLabel,
    required this.captureLabel,
    this.onView,
    this.onCapture,
  });

  final IconData icon;
  final String name;
  final String status;
  final bool isAttached;
  final String viewLabel;
  final String captureLabel;
  final VoidCallback? onView;
  final VoidCallback? onCapture;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: AppSizes.documentRow),
      child: Row(
        children: [
          Container(
            width: AppSizes.smallPill,
            height: AppSizes.smallPill,
            alignment: Alignment.center,
            decoration:
                BoxDecoration( //
                color: palette.circle, //
                border: palette.circleBorder, //
                shape: BoxShape.circle), //
            child: Icon(icon,
                size: AppSizes.iconInCircle, color: palette.iconPlain),
          ),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: AppTextStyles.bodyMedium.tint(palette.text)),
                Text(status,
                    style: AppTextStyles.secondary.tint(palette.textSecondary)),
              ],
            ),
          ),
          Gap.w12,
          AppPressable(
            onTap: isAttached ? onView : onCapture,
            semanticLabel: isAttached ? viewLabel : captureLabel,
            builder: (context, pressed) => Container(
              height: AppSizes.documentPill,
              padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
              decoration: BoxDecoration(
                color: isAttached ? palette.circle : AppColors.ink,
                borderRadius: AppRadii.pillAll,
              ),
              child: AppIconLabel(
                label: isAttached ? viewLabel : captureLabel,
                icon: isAttached ? AppIcons.eye : AppIcons.camera,
                style: AppTextStyles.labelStrong,
                color: isAttached ? palette.text : AppColors.white,
                iconColor: isAttached ? palette.iconPlain : AppColors.lime,
                iconSize: AppSizes.iconSmall,
                gap: Gap.w4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
