import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_checkbox.dart';
import 'app_pressable.dart';

class AppCheckboxRow extends StatelessWidget {
  const AppCheckboxRow(
      {super.key, required this.label, required this.isChecked, this.onTap});

  final String label;
  final bool isChecked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, pressed) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Row(
          children: [
            AppCheckbox(isChecked: isChecked),
            Gap.w12,
            Expanded(
                child: Text(label,
                    style:
                        AppTextStyles.bodyMedium.tint(context.palette.text))),
          ],
        ),
      ),
    );
  }
}
