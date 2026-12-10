import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_route_map_building_data.dart';
import '../../../../../core/widgets/app_segmented_control.dart';
import '../../../domain/entities/security_patrol_point_entity.dart';
import 'security_patrol_list_view_widget.dart';
import 'security_patrol_map_view_widget.dart';

class SecurityPatrolBody extends StatelessWidget {
  const SecurityPatrolBody({
    super.key,
    required this.isMapView,
    required this.guardName,
    required this.startedAt,
    required this.points,
    required this.buildings,
    this.onViewChanged,
  });

  final bool isMapView;
  final String guardName;
  final String startedAt;
  final List<SecurityPatrolPointEntity> points;
  final List<AppRouteMapBuildingData> buildings;
  final ValueChanged<int>? onViewChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmentedControl(
            labels: [
              LocaleKeys.securityPatrolList.tr(),
              LocaleKeys.securityPatrolMap.tr()
            ],
            selectedIndex: isMapView ? 1 : 0,
            onSelected: onViewChanged,
          ),
          Gap.h16,
          isMapView
              ? SecurityPatrolMapViewWidget(
                  points: points, buildings: buildings)
              : SecurityPatrolListViewWidget(
                  guardName: guardName, startedAt: startedAt, points: points),
        ],
      ),
    );
  }
}
