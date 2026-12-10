import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_circle.dart';
import 'app_primary_button.dart';
import 'app_secondary_button.dart';

class AppConfirmSheetContent extends StatelessWidget {
  const AppConfirmSheetContent({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    required this.onCancel,
    this.confirmIcon,
  });

  final IconData icon;
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final IconData? confirmIcon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconCircle(icon: icon, size: AppSizes.avatarLarge),
        Gap.h16,
        Text(title,
            style: AppTextStyles.section.tint(palette.text),
            textAlign: TextAlign.center),
        Gap.h4,
        Text(message,
            style: AppTextStyles.secondary.tint(palette.textSecondary),
            textAlign: TextAlign.center),
        Gap.h24,
        AppPrimaryButton(
            label: confirmLabel, icon: confirmIcon, onPressed: onConfirm),
        Gap.h8,
        AppSecondaryButton(
            label: cancelLabel, isOnCard: true, onPressed: onCancel),
      ],
    );
  }
}
