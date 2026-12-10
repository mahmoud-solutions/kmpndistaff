import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_status_chip.dart';

class AppRowTimeTrailing extends StatelessWidget {
  const AppRowTimeTrailing(
      {super.key,
      required this.time,
      this.isLate = false,
      this.chipIcon,
      this.chipLabel});

  final String time;
  final bool isLate;
  final IconData? chipIcon;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(time,
            style: AppTextStyles.secondary.tint(context.palette.textSecondary)),
        if (isLate) ...[
          Gap.h4,
          AppStatusChip(
              icon: AppIcons.clockAlert, label: LocaleKeys.commonLate.tr())
        ],
        if (!isLate && chipIcon != null && chipLabel != null) ...[
          Gap.h4,
          AppStatusChip(icon: chipIcon!, label: chipLabel!),
        ],
      ],
    );
  }
}
