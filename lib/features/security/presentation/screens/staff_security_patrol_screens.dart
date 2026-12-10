import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_route_point_state.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_patrol_entity.dart';
import '../../domain/entities/security_patrol_point_entity.dart';
import '../../domain/usecases/get_security_patrol_detail.dart';
import '../../domain/usecases/get_security_patrol_overview.dart';
import '../../domain/usecases/report_security_incident.dart';
import '../security_routes.dart';
import '../widgets/security_new_incident/security_new_incident_body.dart';
import '../widgets/security_patrol/security_patrol_body.dart';
import '../widgets/security_patrols/security_patrols_body.dart';
import '../widgets/security_shared/security_list_map_scope_widget.dart';

class StaffSecurityPatrolsScreen extends StatelessWidget {
  const StaffSecurityPatrolsScreen({super.key});

  static SecurityPatrolEntity _patrolOf(SecurityPatrolRunEntity run) =>
      SecurityPatrolEntity(
        id: run.runId,
        icon: run.isCompleted ? AppIcons.circleCheck : AppIcons.route,
        title: run.routeKey,
        line: run.isCompleted
            ? LocaleKeys.securityPatrolsCompletedLine.tr(namedArgs: {
                'done': ltrIsolate('${run.done}'),
                'total': ltrIsolate('${run.total}'),
              })
            : LocaleKeys.securityBackendStaffNumber
                .tr(namedArgs: {'id': ltrIsolate('${run.guardProfileId}')}),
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

class StaffSecurityNewIncidentScreen extends StatefulWidget {
  const StaffSecurityNewIncidentScreen({super.key});

  @override
  State<StaffSecurityNewIncidentScreen> createState() =>
      _StaffSecurityNewIncidentScreenState();
}

class _StaffSecurityNewIncidentScreenState
    extends State<StaffSecurityNewIncidentScreen> {
  static const List<String> _presetTypes = [
    'parking',
    'suspicious_person',
    'damage',
    'other_problem',
  ];

  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  int _typeIndex = 0;
  int _presetIndex = 0;

  @override
  void dispose() {
    _placeController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  String get _resolvedTypeCode {
    if (_typeIndex == 3) return 'fire_risk';
    if (_typeIndex == 2) return 'damage';
    return _presetTypes[_presetIndex];
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.securityNewIncidentTitle.tr()),
        body: SecurityNewIncidentBody(
          types: [
            LocaleKeys.securityNewIncidentTypeSecurity.tr(),
            LocaleKeys.securityNewIncidentTypeSafety.tr(),
            LocaleKeys.securityNewIncidentTypeDamage.tr(),
            LocaleKeys.securityNewIncidentTypeFire.tr(),
          ],
          presets: [
            LocaleKeys.securityNewIncidentWhatCar.tr(),
            LocaleKeys.securityNewIncidentWhatPerson.tr(),
            LocaleKeys.securityNewIncidentWhatDoor.tr(),
            LocaleKeys.securityNewIncidentWhatOther.tr(),
          ],
          duplicateLine: '',
          initialPlace: '',
          showDuplicateNotice: false,
          onTypeSelected: (index) => _typeIndex = index,
          onPresetSelected: (index) => _presetIndex = index,
          placeController: _placeController,
          detailsController: _detailsController,
        ),
        pinned: AppPinnedActions(
          primary: AppPrimaryButton(
            label: LocaleKeys.securityNewIncidentSend.tr(),
            icon: AppIcons.send,
            isLoading: isBusy,
            onPressed: () {
              final place = _placeController.text.trim();
              if (place.isEmpty) {
                context.showAppMessage(
                    LocaleKeys.securityBackendPlaceRequired.tr());
                return;
              }
              send<SecurityReportedIncidentEntity>(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<ReportSecurityIncident>()(
                    ReportSecurityIncidentParams(
                      compoundId: compoundId,
                      typeCode: _resolvedTypeCode,
                      place: place,
                      description: _detailsController.text,
                    ),
                  ),
                ),
                onSuccess: (reported) {
                  context.showAppMessage(
                    LocaleKeys.securityBackendIncidentReported.tr(namedArgs: {
                      'id': ltrIsolate('${reported.incidentId}')
                    }),
                  );
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
