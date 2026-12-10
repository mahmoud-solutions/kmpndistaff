import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/admin_decision_entity.dart';
import '../../domain/entities/admin_decision_kind.dart';
import '../admin_routes.dart';
import '../widgets/admin_overview/admin_overview_body.dart';
import '../../../auth/presentation/staff_compound.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  List<AdminDecisionEntity> get _decisions => [
        AdminDecisionEntity(
          id: 'ayman-no-show',
          kind: AdminDecisionKind.absence,
          icon: AppIcons.userX,
          title: LocaleKeys.adminSampleAymanNoShow.tr(),
          line: LocaleKeys.adminSampleAymanNoShowLine
              .tr(namedArgs: {'time': formatClock('14:00')}),
        ),
        AdminDecisionEntity(
          id: 'service-gate-night',
          kind: AdminDecisionKind.uncoveredShift,
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.adminSampleServiceGateUnguarded.tr(),
          line: LocaleKeys.adminSampleWednesdayNight.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: AdminOverviewBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesAdminStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesAdminTitle.tr(),
            'post': LocaleKeys.rolesAdminPost.tr()
          },
        ),
        entriesToday: 128,
        openTasks: 4,
        decisions: _decisions,
        facts: [
          AppFactData(
              number: ltrIsolate('2'),
              words: LocaleKeys.adminOverviewOpenIncidents.tr()),
          AppFactData(
            number: ltrIsolate('6'),
            words: LocaleKeys.adminOverviewGuardsOnDuty
                .tr(namedArgs: {'total': ltrIsolate('7')}),
          ),
          AppFactData(
              number: ltrIsolate('77%'),
              words: LocaleKeys.adminOverviewCollection.tr()),
        ],
        onDecisionPressed: (decision) => context.push(switch (decision.kind) {
          AdminDecisionKind.absence => AdminRoutes.overviewAttendance,
          AdminDecisionKind.uncoveredShift =>
            AdminRoutes.overviewCover(decision.id),
        }),
      ),
    );
  }
}
