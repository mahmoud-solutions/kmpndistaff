import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_takeover_hero.dart';

class GatePatrolRecordedBody extends StatelessWidget {
  const GatePatrolRecordedBody({
    super.key,
    required this.pointNumber,
    required this.pointName,
    required this.recordedAt,
    required this.nextPointName,
    required this.distanceMeters,
    required this.remainingPoints,
  });

  final int pointNumber;
  final String pointName;
  final String recordedAt;
  final String nextPointName;
  final int distanceMeters;
  final int remainingPoints;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTakeoverHero(
            icon: AppIcons.check,
            title: LocaleKeys.gatePatrolRecordedTitle
                .tr(namedArgs: {'number': ltrIsolate('$pointNumber')}),
            line: LocaleKeys.gatePatrolRecordedLine.tr(namedArgs: {
              'name': pointName,
              'time': formatClock(recordedAt)
            }),
          ),
          Gap.h32,
          AppCard(
            child: AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: forwardArrowIcon(context),
                  label: LocaleKeys.gatePatrolNextPoint.tr(),
                  value: nextPointName,
                ),
                AppInfoLineData(
                  icon: AppIcons.footprints,
                  label: LocaleKeys.gatePatrolDistance.tr(),
                  value: LocaleKeys.gatePatrolMeters
                      .tr(namedArgs: {'count': ltrIsolate('$distanceMeters')}),
                ),
                AppInfoLineData(
                  icon: AppIcons.route,
                  label: LocaleKeys.gatePatrolRemaining.tr(),
                  value: LocaleKeys.gatePatrolRemainingPoints
                      .tr(namedArgs: {'count': ltrIsolate('$remainingPoints')}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
