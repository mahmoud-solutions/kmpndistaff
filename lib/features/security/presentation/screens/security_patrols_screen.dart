import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_patrol_entity.dart';
import '../security_routes.dart';
import '../widgets/security_patrols/security_patrols_body.dart';

class SecurityPatrolsScreen extends StatelessWidget {
  const SecurityPatrolsScreen({super.key});

  SecurityPatrolEntity get _current => SecurityPatrolEntity(
        id: 'night',
        icon: AppIcons.route,
        title: LocaleKeys.securitySampleNightPatrol.tr(),
        line: LocaleKeys.securityPatrolsStartedLine.tr(
          namedArgs: {
            'name': LocaleKeys.securitySampleSherifName.tr(),
            'time': formatClock('22:04')
          },
        ),
        progressLabel: LocaleKeys.commonProgress
            .tr(namedArgs: {'done': ltrIsolate('4'), 'total': ltrIsolate('9')}),
      );

  List<SecurityPatrolEntity> get _today => [
        SecurityPatrolEntity(
          id: 'dawn',
          icon: AppIcons.circleCheck,
          title: LocaleKeys.securitySampleDawnPatrol.tr(),
          line: LocaleKeys.securityPatrolsCompletedLine.tr(
              namedArgs: {'done': ltrIsolate('9'), 'total': ltrIsolate('9')}),
          time: '04:00',
        ),
        SecurityPatrolEntity(
          id: 'morning',
          icon: AppIcons.calendarClock,
          title: LocaleKeys.securitySampleMorningPatrol.tr(),
          line: LocaleKeys.securityPatrolsScheduled.tr(),
          time: '06:30',
        ),
        SecurityPatrolEntity(
          id: 'noon',
          icon: AppIcons.calendarClock,
          title: LocaleKeys.securitySampleNoonPatrol.tr(),
          line: LocaleKeys.securityPatrolsScheduled.tr(),
          time: '13:00',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: SecurityPatrolsBody(
        current: _current,
        today: _today,
        onPatrolPressed: (patrol) =>
            context.push(SecurityRoutes.patrol(patrol.id)),
      ),
    );
  }
}
