import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_pressable.dart';
import 'app_switch.dart';

class AppToggleRow extends StatelessWidget {
  const AppToggleRow(
      {super.key,
      required this.title,
      this.line,
      required this.isOn,
      this.onChanged});

  final String title;
  final String? line;
  final bool isOn;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onChanged == null ? null : () => onChanged!(!isOn),
      semanticLabel: title,
      builder: (context, pressed) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.toggleRow),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTextStyles.body.tint(palette.text)),
                  if (line != null)
                    Text(line!,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                ],
              ),
            ),
            Gap.w12,
            AppSwitch(isOn: isOn),
          ],
        ),
      ),
    );
  }
}
