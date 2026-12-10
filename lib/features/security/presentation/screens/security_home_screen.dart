import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/security_incident_entity.dart';
import '../../domain/entities/security_late_guard_entity.dart';
import '../security_routes.dart';
import '../widgets/security_home/security_home_body.dart';
import '../../../auth/presentation/staff_compound.dart';

class SecurityHomeScreen extends StatelessWidget {
  const SecurityHomeScreen({super.key});

  List<SecurityIncidentEntity> get _incidents => [
        SecurityIncidentEntity(
          id: 'abandoned-car',
          icon: AppIcons.car,
          title: LocaleKeys.securitySampleAbandonedCar.tr(),
          reporterName: LocaleKeys.securitySampleHossamName.tr(),
          reportedAt: '02:40',
          plateLetters: LocaleKeys.securitySamplePlateLetters.tr(),
          plateDigits: '9087',
        ),
        SecurityIncidentEntity(
          id: 'blocked-exit',
          icon: AppIcons.doorClosed,
          title: LocaleKeys.securitySampleBlockedExit.tr(),
          reporterName: LocaleKeys.securitySampleSherifName.tr(),
          reportedAt: '09:15',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: SecurityHomeBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesSecurityStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleName: LocaleKeys.rolesSecurityTitle.tr(),
        postName: LocaleKeys.rolesSecurityPost.tr(),
        openIncidentsCount: 2,
        patrolDoneCount: 4,
        patrolTotalCount: 9,
        incidents: _incidents,
        lateGuard: SecurityLateGuardEntity(
          name: LocaleKeys.securitySampleAymanName.tr(),
          minutesLate: 25,
          postName: LocaleKeys.securitySampleServiceGate.tr(),
        ),
        onOpenIncidentsPressed: () => context.go(SecurityRoutes.incidents),
        onPatrolPressed: () => context.go(SecurityRoutes.patrols),
        onViewAllPressed: () => context.go(SecurityRoutes.incidents),
        onIncidentPressed: (incident) =>
            context.push(SecurityRoutes.homeIncident(incident.id)),
        onShortcutPressed: (index) => context.push(switch (index) {
          0 => SecurityRoutes.cameras,
          1 => SecurityRoutes.gates,
          2 => SecurityRoutes.handovers,
          _ => SecurityRoutes.report,
        }),
      ),
    );
  }
}
