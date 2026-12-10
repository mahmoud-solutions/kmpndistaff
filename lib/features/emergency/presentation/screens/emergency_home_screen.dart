import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_home/emergency_home_body.dart';

class EmergencyHomeScreen extends StatelessWidget {
  const EmergencyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: EmergencyHomeBody(
        staffName: LocaleKeys.rolesEmergencyStaff.tr(),
        roleName: LocaleKeys.rolesEmergencyTitle.tr(),
        postName: LocaleKeys.rolesEmergencyPost.tr(),
        openCasesCount: 1,
        yesterdayCasesCount: 1,
        caseTitle: LocaleKeys.emergencySampleMedicalTitle.tr(),
        caseLine: LocaleKeys.emergencySampleSosLine.tr(),
        caseSince: LocaleKeys.emergencySampleAMinuteAgo.tr(),
        onOpenCasesPressed: () => context.go(EmergencyRoutes.cases),
        onCasePressed: () => context.push(EmergencyRoutes.sos),
        onDeclarePressed: () => context.push(EmergencyRoutes.declare),
      ),
    );
  }
}
