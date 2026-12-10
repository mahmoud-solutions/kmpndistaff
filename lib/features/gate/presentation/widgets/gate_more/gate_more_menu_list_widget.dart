import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../gate_routes.dart';

class GateMoreMenuListWidget extends StatelessWidget {
  const GateMoreMenuListWidget({
    super.key,
    required this.nextPatrolTime,
    required this.coverName,
    required this.nextShiftName,
    required this.shiftEndTime,
  });

  final String nextPatrolTime;
  final String coverName;
  final String nextShiftName;
  final String shiftEndTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          AppListRowCard(
            icon: AppIcons.route,
            title: LocaleKeys.gateMorePatrol.tr(),
            subtitle: LocaleKeys.gateMorePatrolLine
                .tr(namedArgs: {'time': formatClock(nextPatrolTime)}),
            onTap: () => context.push(GateRoutes.patrol),
          ),
          AppListRowCard(
            icon: AppIcons.triangleAlert,
            title: LocaleKeys.gateMoreReport.tr(),
            subtitle: LocaleKeys.gateMoreReportLine.tr(),
            onTap: () => context.push(GateRoutes.reportIssue),
          ),
          AppListRowCard(
            icon: AppIcons.coffee,
            title: LocaleKeys.gateMoreStartBreak.tr(),
            subtitle: LocaleKeys.gateMoreStartBreakLine
                .tr(namedArgs: {'name': coverName}),
            onTap: () => context.push(AppRoutes.breakFor(StaffRole.gate)),
          ),
          AppListRowCard(
            icon: AppIcons.arrowLeftRight,
            title: LocaleKeys.gateMoreHandover.tr(),
            subtitle: LocaleKeys.gateMoreHandoverLine.tr(
              namedArgs: {
                'name': nextShiftName,
                'time': formatClock(shiftEndTime)
              },
            ),
            onTap: () => context.push(AppRoutes.shiftEndFor(StaffRole.gate)),
          ),
        ],
      ),
    );
  }
}
