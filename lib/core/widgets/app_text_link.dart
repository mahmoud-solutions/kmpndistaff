import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_pressable.dart';

class AppTextLink extends StatelessWidget {
  const AppTextLink({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEnabled = onPressed != null;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Align(
          widthFactor: 1,
          child: Text(
            label,
            style: AppTextStyles.labelStrong.copyWith(
              color: isEnabled ? palette.text : palette.textSecondary,
              decoration: isEnabled && !palette.isDark
                  ? TextDecoration.underline
                  : null,
              decorationColor: palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
