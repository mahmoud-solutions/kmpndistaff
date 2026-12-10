import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_dark_info_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_summary_card.dart';

class AdminSubscriptionBody extends StatelessWidget {
  const AdminSubscriptionBody({
    super.key,
    required this.units,
    required this.ofPlan,
    required this.facts,
    required this.limitLine,
  });

  final String units;
  final String ofPlan;
  final List<AppInfoLineData> facts;
  final String limitLine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(
                icon: AppIcons.badgeCheck,
                label: LocaleKeys.adminSubscriptionActive.tr()),
            title: units,
            line: ofPlan,
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
          Gap.h12,
          AppDarkInfoCard(
              icon: AppIcons.info,
              title: LocaleKeys.adminSubscriptionNearLimit.tr(),
              line: limitLine),
        ],
      ),
    );
  }
}
