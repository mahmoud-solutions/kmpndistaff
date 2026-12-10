import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_dark_card.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class ShiftStartSummaryCardWidget extends StatelessWidget {
  const ShiftStartSummaryCardWidget({
    super.key,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.postName,
    required this.roleName,
  });

  final String date;
  final String startTime;
  final String endTime;
  final String postName;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(icon: AppIcons.calendar, label: date),
            Gap.h16,
            Text(formatTimeRange(startTime, endTime),
                style: AppTextStyles.bigNumber.tint(context.palette.text)),
            Gap.h4,
            Text(
              LocaleKeys.shiftPostLine
                  .tr(namedArgs: {'post': postName, 'role': roleName}),
              style: AppTextStyles.body.tint(context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
