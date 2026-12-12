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
    this.nextPatrolTime,
    this.coverName,
    this.nextShiftName,
    required this.shiftEndTime,
  });

  /// Null with a backend (no patrol schedule, cover or next person yet):
  /// the rows then show a general line instead of a name or a time.
  final String? nextPatrolTime;
  final String? coverName;
  final String? nextShiftName;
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
            subtitle: nextPatrolTime == null
                ? LocaleKeys.gateMorePatrolLineBackend.tr()
                : LocaleKeys.gateMorePatrolLine
                    .tr(namedArgs: {'time': formatClock(nextPatrolTime!)}),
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
            subtitle: coverName == null
                ? LocaleKeys.gateMoreStartBreakLineBackend.tr()
                : LocaleKeys.gateMoreStartBreakLine
                    .tr(namedArgs: {'name': coverName!}),
            onTap: () => context.push(AppRoutes.breakFor(StaffRole.gate)),
          ),
          AppListRowCard(
            icon: AppIcons.arrowLeftRight,
            title: LocaleKeys.gateMoreHandover.tr(),
            subtitle: nextShiftName == null
                ? LocaleKeys.gateMoreHandoverLineBackend
                    .tr(namedArgs: {'time': formatClock(shiftEndTime)})
                : LocaleKeys.gateMoreHandoverLine.tr(
                    namedArgs: {
                      'name': nextShiftName!,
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
