import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import 'security_guard_header_widget.dart';

class SecurityGuardBody extends StatelessWidget {
  const SecurityGuardBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.shiftStart,
    required this.shiftEnd,
    required this.doneCount,
    required this.totalCount,
    required this.lastPoint,
    required this.nextPoint,
  });

  final String letter;
  final String name;
  final String line;
  final String shiftStart;
  final String shiftEnd;
  final int doneCount;
  final int totalCount;
  final String lastPoint;
  final String nextPoint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SecurityGuardHeaderWidget(letter: letter, name: name, line: line),
            Gap.h16,
            AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: AppIcons.clock,
                  label: LocaleKeys.securityGuardShift.tr(),
                  value: formatTimeRange(shiftStart, shiftEnd),
                ),
                AppInfoLineData(
                  icon: AppIcons.route,
                  label: LocaleKeys.securityGuardPatrol.tr(),
                  value: LocaleKeys.securityPatrolPoints.tr(
                    namedArgs: {
                      'done': ltrIsolate('$doneCount'),
                      'total': ltrIsolate('$totalCount')
                    },
                  ),
                ),
                AppInfoLineData(
                    icon: AppIcons.mapPin,
                    label: LocaleKeys.securityGuardLastPoint.tr(),
                    value: lastPoint),
                AppInfoLineData(
                  icon: forwardArrowIcon(context),
                  label: LocaleKeys.securityGuardNext.tr(),
                  value: nextPoint,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
