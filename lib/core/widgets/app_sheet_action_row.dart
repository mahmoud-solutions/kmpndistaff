import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_circle.dart';
import 'app_pressable.dart';

class AppSheetActionRow extends StatelessWidget {
  const AppSheetActionRow(
      {super.key, required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: SizedBox(
          height: AppSizes.sheetActionRow,
          child: Row(
            children: [
              AppIconCircle(icon: icon, size: AppSizes.smallCircle),
              Gap.w12,
              Expanded(
                child: Text(label,
                    style: AppTextStyles.bodyMedium.tint(context.palette.text),
                    maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
