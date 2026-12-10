import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_route_map_building_data.dart';
import '../../../../core/widgets/app_route_map_marker_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_guard_entity.dart';
import '../security_routes.dart';
import '../widgets/security_guards/security_guards_body.dart';
import '../widgets/security_shared/security_list_map_scope_widget.dart';

class SecurityGuardsScreen extends StatelessWidget {
  const SecurityGuardsScreen({super.key, this.initialMapView = false});

  final bool initialMapView;

  List<String> get _filters => [
        LocaleKeys.securityGuardsFilterAll
            .tr(namedArgs: {'count': ltrIsolate('7')}),
        LocaleKeys.securityGuardsFilterGates
            .tr(namedArgs: {'count': ltrIsolate('3')}),
        LocaleKeys.securityGuardsFilterPatrol
            .tr(namedArgs: {'count': ltrIsolate('1')}),
        LocaleKeys.securityGuardsFilterBreak
            .tr(namedArgs: {'count': ltrIsolate('1')}),
      ];

  List<SecurityGuardEntity> get _guards => [
        SecurityGuardEntity(
          id: 'mahmoud',
          letter: LocaleKeys.securitySampleMahmoudLetter.tr(),
          name: LocaleKeys.securitySampleMahmoudName.tr(),
          line: LocaleKeys.securitySampleGuard1Line.tr(),
          time: LocaleKeys.securitySampleNow.tr(),
        ),
        SecurityGuardEntity(
          id: 'sayed',
          letter: LocaleKeys.securitySampleSayedLetter.tr(),
          name: LocaleKeys.securitySampleSayedName.tr(),
          line: LocaleKeys.securitySampleGuard2Line.tr(),
          time: LocaleKeys.securitySampleMinutes4.tr(),
        ),
        SecurityGuardEntity(
          id: 'emad',
          letter: LocaleKeys.securitySampleEmadLetter.tr(),
          name: LocaleKeys.securitySampleEmadName.tr(),
          line: LocaleKeys.securitySampleGuard3Line.tr(),
          time: LocaleKeys.securitySampleMinutes22.tr(),
        ),
        SecurityGuardEntity(
          id: 'sherif',
          letter: LocaleKeys.securitySampleSherifLetter.tr(),
          name: LocaleKeys.securitySampleSherifName.tr(),
          line: LocaleKeys.securitySampleGuard4Line.tr(),
          time: LocaleKeys.securitySampleMinutes8.tr(),
        ),
        SecurityGuardEntity(
          id: 'waleed',
          letter: LocaleKeys.securitySampleWaleedLetter.tr(),
          name: LocaleKeys.securitySampleWaleedName.tr(),
          line: LocaleKeys.securitySampleGuard5Line.tr(),
          time: LocaleKeys.securitySampleMinutes15.tr(),
        ),
        SecurityGuardEntity(
          id: 'ayman',
          letter: LocaleKeys.securitySampleAymanLetter.tr(),
          name: LocaleKeys.securitySampleAymanName.tr(),
          line: LocaleKeys.securitySampleGuard6Line.tr(),
          time: LocaleKeys.securitySampleNoTime.tr(),
          isLate: true,
        ),
        SecurityGuardEntity(
          id: 'hossam',
          letter: LocaleKeys.securitySampleHossamLetter.tr(),
          name: LocaleKeys.securitySampleHossamName.tr(),
          line: LocaleKeys.securitySampleGuard7Line.tr(),
          time: formatClock('06:00'),
        ),
      ];

  List<AppRouteMapBuildingData> get _buildings => [
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapMainGate.tr(),
            area: const Rect.fromLTWH(0.6, 0.84, 0.36, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapGate2.tr(),
            area: const Rect.fromLTWH(0.66, 0.06, 0.3, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapServiceGate.tr(),
            area: const Rect.fromLTWH(0.04, 0.84, 0.32, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapClub.tr(),
            area: const Rect.fromLTWH(0.6, 0.38, 0.34, 0.2)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapBuilding5.tr(),
            area: const Rect.fromLTWH(0.3, 0.42, 0.24, 0.16)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapZoneB.tr(),
            area: const Rect.fromLTWH(0.04, 0.08, 0.3, 0.22)),
      ];

  List<AppRouteMapMarkerData> get _markers => [
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleMahmoudLetter.tr(),
            label: LocaleKeys.securitySampleMahmoudShort.tr(),
            position: const Offset(0.78, 0.7)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleSayedLetter.tr(),
            label: LocaleKeys.securitySampleSayedShort.tr(),
            position: const Offset(0.81, 0.2)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleEmadLetter.tr(),
            label: LocaleKeys.securitySampleEmadShort.tr(),
            position: const Offset(0.2, 0.7)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleSherifLetter.tr(),
            label: LocaleKeys.securitySampleSherifShort.tr(),
            position: const Offset(0.42, 0.62)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleWaleedLetter.tr(),
            label: LocaleKeys.securitySampleWaleedShort.tr(),
            position: const Offset(0.77, 0.48)),
      ];

  @override
  Widget build(BuildContext context) {
    final buildings = _buildings;
    final markers = _markers;
    return SecurityListMapScopeWidget(
      initialMapView: initialMapView,
      builder: (context, isMapView, onViewChanged) => AppScaffold(
        hasTabBar: true,
        body: SecurityGuardsBody(
          guardsCount: 7,
          isMapView: isMapView,
          onViewChanged: onViewChanged,
          filters: _filters,
          guards: _guards,
          buildings: buildings,
          markers: markers,
          missingGuardName: LocaleKeys.securitySampleAymanName.tr(),
          onGuardPressed: (guard) =>
              context.push(SecurityRoutes.guard(guard.id)),
        ),
      ),
    );
  }
}
