import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_route_point_state.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_patrol_entity.dart';
import '../../domain/entities/security_patrol_point_entity.dart';
import '../../domain/usecases/get_security_patrol_detail.dart';
import '../../domain/usecases/get_security_patrol_overview.dart';
import '../security_routes.dart';
import '../widgets/security_patrol/security_patrol_body.dart';
import '../widgets/security_patrols/security_patrols_body.dart';
import '../widgets/security_shared/security_list_map_scope_widget.dart';

class StaffSecurityPatrolsScreen extends StatelessWidget {
  const StaffSecurityPatrolsScreen({super.key});

  static SecurityPatrolEntity _patrolOf(SecurityPatrolRunEntity run) =>
      SecurityPatrolEntity(
        id: run.runId,
        icon: run.isCompleted ? AppIcons.circleCheck : AppIcons.route,
        title: run.routeKey == 'night'
            ? LocaleKeys.securityPatrolsRouteNight.tr()
            : LocaleKeys.securityPatrolsRouteOther
                .tr(namedArgs: {'name': run.routeKey}),
        line: LocaleKeys.securityPatrolsStartedLine.tr(namedArgs: {
          'name': run.guardName ??
              LocaleKeys.securityBackendStaffNumber
                  .tr(namedArgs: {'id': ltrIsolate('${run.guardProfileId}')}),
          'time': run.startedAt == null
              ? ''
              : formatClock(clockOf(run.startedAt!)),
        }),
        progressLabel: LocaleKeys.commonProgress.tr(namedArgs: {
          'done': ltrIsolate('${run.done}'),
          'total': ltrIsolate('${run.total}'),
        }),
      );

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<SecurityPatrolRunEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetSecurityPatrolOverview>()(compoundId),
      ),
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 30),
      builder: (context, runs, reload) {
        if (runs.isEmpty) {
          return AppScaffold(
            hasTabBar: true,
            body: AppStatusBody.message(
              icon: AppIcons.route,
              title: LocaleKeys.securityBackendNoPatrols.tr(),
              line: '',
            ),
          );
        }
        final active =
            runs.where((run) => !run.isCompleted).firstOrNull ?? runs.first;
        final others = [
          for (final run in runs)
            if (run.runId != active.runId) _patrolOf(run),
        ];
        return AppScaffold(
          hasTabBar: true,
          body: SecurityPatrolsBody(
            current: _patrolOf(active),
            today: others,
            onPatrolPressed: (patrol) =>
                context.push(SecurityRoutes.patrol(patrol.id)),
          ),
        );
      },
    );
  }
}

class StaffSecurityPatrolScreen extends StatelessWidget {
  const StaffSecurityPatrolScreen({super.key, required this.patrolId});

  final String patrolId;

  List<SecurityPatrolPointEntity> _pointsOf(SecurityPatrolDetailEntity detail) {
    final total = detail.total;
    final done = detail.done;
    return [
      for (var i = 0; i < total; i++)
        SecurityPatrolPointEntity(
          number: i + 1,
          place: i == done && detail.nextPointName != null
              ? detail.nextPointName!
              : LocaleKeys.securityBackendPointIndex
                  .tr(namedArgs: {'number': ltrIsolate('${i + 1}')}),
          checkFor: i == done ? (detail.nextPointCheck ?? '') : '',
          state: i < done
              ? AppRoutePointState.done
              : i == done
                  ? AppRoutePointState.next
                  : AppRoutePointState.remaining,
          mapPosition: Offset(0.2 + ((i % 3) * 0.3), 0.2 + ((i ~/ 3) * 0.25)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityPatrolsTitle.tr());
    return AppLoadView<SecurityPatrolDetailEntity>(
      load: () => serviceLocator<GetSecurityPatrolDetail>()(patrolId),
      backRow: backRow,
      builder: (context, detail, reload) => SecurityListMapScopeWidget(
        initialMapView: false,
        builder: (context, isMapView, onViewChanged) => AppScaffold(
          backRow: backRow,
          body: SecurityPatrolBody(
            isMapView: isMapView,
            onViewChanged: onViewChanged,
            guardName: LocaleKeys.securityPatrolsTitle.tr(),
            startedAt: '',
            points: _pointsOf(detail),
            buildings: const [],
          ),
        ),
      ),
    );
  }
}
