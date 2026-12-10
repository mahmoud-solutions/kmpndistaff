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

class SecurityPatrolSummaryCardWidget extends StatelessWidget {
  const SecurityPatrolSummaryCardWidget({
    super.key,
    required this.guardName,
    required this.doneCount,
    required this.totalCount,
    required this.startedAt,
    required this.nextPointName,
  });

  final String guardName;
  final int doneCount;
  final int totalCount;
  final String startedAt;
  final String nextPointName;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(icon: AppIcons.user, label: guardName),
            Gap.h12,
            Text(
              LocaleKeys.securityPatrolPoints.tr(
                namedArgs: {
                  'done': ltrIsolate('$doneCount'),
                  'total': ltrIsolate('$totalCount')
                },
              ),
              style: AppTextStyles.bigNumber.tint(context.palette.text),
            ),
            Gap.h4,
            Text(
              LocaleKeys.securityPatrolProgressLine.tr(namedArgs: {
                'time': formatClock(startedAt),
                'name': nextPointName
              }),
              style: AppTextStyles.body.tint(context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
