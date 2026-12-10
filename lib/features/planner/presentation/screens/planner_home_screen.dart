import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../planner_routes.dart';
import '../widgets/planner_home/planner_home_body.dart';
import '../../../auth/presentation/staff_compound.dart';

class PlannerHomeScreen extends StatelessWidget {
  const PlannerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: PlannerHomeBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesPlannerStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesPlannerTitle.tr(),
            'post': LocaleKeys.rolesPlannerPost.tr()
          },
        ),
        inProgressCount: 14,
        waitingPartCount: 3,
        decisionTitle: LocaleKeys.plannerSampleCorridorLight.tr(),
        decisionLine: LocaleKeys.plannerSampleCorridorLine.tr(),
        onInProgressPressed: () => context.go(PlannerRoutes.tasks),
        onDecidePressed: () =>
            context.push(PlannerRoutes.decision('corridor-light')),
        onNewTaskPressed: () => context.push(PlannerRoutes.newTask),
      ),
    );
  }
}
