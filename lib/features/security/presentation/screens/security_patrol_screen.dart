import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_route_map_building_data.dart';
import '../../../../core/widgets/app_route_point_state.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_small_pill_button.dart';
import '../../domain/entities/security_patrol_point_entity.dart';
import '../widgets/security_patrol/security_patrol_body.dart';
import '../widgets/security_shared/security_list_map_scope_widget.dart';

class SecurityPatrolScreen extends StatelessWidget {
  const SecurityPatrolScreen(
      {super.key, required this.patrolId, this.initialMapView = false});

  final String patrolId;
  final bool initialMapView;

  List<SecurityPatrolPointEntity> get _points => [
        SecurityPatrolPointEntity(
            number: 1,
            place: LocaleKeys.securitySampleP1.tr(),
            checkFor: LocaleKeys.securitySampleP1Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.82, 0.9),
            time: '22:06'),
        SecurityPatrolPointEntity(
            number: 2,
            place: LocaleKeys.securitySampleP2.tr(),
            checkFor: LocaleKeys.securitySampleP2Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.8, 0.62),
            time: '22:14'),
        SecurityPatrolPointEntity(
            number: 3,
            place: LocaleKeys.securitySampleP3.tr(),
            checkFor: LocaleKeys.securitySampleP3Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.78, 0.3),
            time: '22:23'),
        SecurityPatrolPointEntity(
            number: 4,
            place: LocaleKeys.securitySampleP4.tr(),
            checkFor: LocaleKeys.securitySampleP4Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.55, 0.12),
            time: '22:31'),
        SecurityPatrolPointEntity(
            number: 5,
            place: LocaleKeys.securitySampleP5.tr(),
            checkFor: LocaleKeys.securitySampleP5Check.tr(),
            state: AppRoutePointState.next,
            mapPosition: const Offset(0.5, 0.42)),
        SecurityPatrolPointEntity(
            number: 6,
            place: LocaleKeys.securitySampleP6.tr(),
            checkFor: LocaleKeys.securitySampleP6Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.2, 0.2)),
        SecurityPatrolPointEntity(
            number: 7,
            place: LocaleKeys.securitySampleP7.tr(),
            checkFor: LocaleKeys.securitySampleP7Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.18, 0.48)),
        SecurityPatrolPointEntity(
            number: 8,
            place: LocaleKeys.securitySampleP8.tr(),
            checkFor: LocaleKeys.securitySampleP8Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.2, 0.82)),
        SecurityPatrolPointEntity(
            number: 9,
            place: LocaleKeys.securitySampleP9.tr(),
            checkFor: LocaleKeys.securitySampleP9Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.48, 0.72)),
      ];

  List<AppRouteMapBuildingData> get _buildings => [
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapMainGate.tr(),
            area: const Rect.fromLTWH(0.62, 0.86, 0.34, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapZoneA.tr(),
            area: const Rect.fromLTWH(0.66, 0.5, 0.3, 0.22)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapClub.tr(),
            area: const Rect.fromLTWH(0.64, 0.16, 0.32, 0.2)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapBuilding5.tr(),
            area: const Rect.fromLTWH(0.36, 0.3, 0.24, 0.16)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapZoneB.tr(),
            area: const Rect.fromLTWH(0.04, 0.06, 0.3, 0.2)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapGarageB.tr(),
            area: const Rect.fromLTWH(0.04, 0.36, 0.26, 0.18)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapServiceGate.tr(),
            area: const Rect.fromLTWH(0.04, 0.86, 0.32, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapPool.tr(),
            area: const Rect.fromLTWH(0.36, 0.6, 0.24, 0.16)),
      ];

  @override
  Widget build(BuildContext context) {
    final guardName = LocaleKeys.securitySampleSherifName.tr();
    final points = _points;
    return SecurityListMapScopeWidget(
      initialMapView: initialMapView,
      builder: (context, isMapView, onViewChanged) => AppScaffold(
        backRow: AppBackRow(
          title: LocaleKeys.securitySampleNightPatrol.tr(),
          trailingAction: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: () {}),
        ),
        body: SecurityPatrolBody(
          isMapView: isMapView,
          onViewChanged: onViewChanged,
          guardName: guardName,
          startedAt: '22:04',
          points: points,
          buildings: _buildings,
        ),
        pinned: isMapView
            ? AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.securityPatrolCallName
                      .tr(namedArgs: {'name': guardName}),
                  icon: AppIcons.phone,
                  onPressed: () {},
                ),
              )
            : null,
      ),
    );
  }
}
