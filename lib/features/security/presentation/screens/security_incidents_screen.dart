import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_incident_entity.dart';
import '../security_routes.dart';
import '../widgets/security_incidents/security_incidents_body.dart';

class SecurityIncidentsScreen extends StatelessWidget {
  const SecurityIncidentsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.securityIncidentsOpen
            .tr(namedArgs: {'count': ltrIsolate('2')}),
        LocaleKeys.securityIncidentsClosed
            .tr(namedArgs: {'count': ltrIsolate('1')}),
      ];

  List<SecurityIncidentEntity> get _incidents => [
        SecurityIncidentEntity(
          id: 'abandoned-car',
          icon: AppIcons.car,
          title: LocaleKeys.securitySampleAbandonedCar.tr(),
          reporterName: LocaleKeys.securitySampleHossamName.tr(),
          reportedAt: '02:40',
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
      hasTabBar: true,
      body: SecurityIncidentsBody(
        filters: _filters,
        incidents: _incidents,
        onNewIncidentPressed: () => context.push(SecurityRoutes.newIncident),
        onIncidentPressed: (incident) =>
            context.push(SecurityRoutes.incident(incident.id)),
      ),
    );
  }
}
