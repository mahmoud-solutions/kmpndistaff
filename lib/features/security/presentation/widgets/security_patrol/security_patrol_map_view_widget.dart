import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_route_map.dart';
import '../../../../../core/widgets/app_route_map_building_data.dart';
import '../../../../../core/widgets/app_route_map_point_data.dart';
import '../../../domain/entities/security_patrol_point_entity.dart';
import 'security_patrol_legend_widget.dart';

class SecurityPatrolMapViewWidget extends StatelessWidget {
  const SecurityPatrolMapViewWidget(
      {super.key, required this.points, required this.buildings});

  final List<SecurityPatrolPointEntity> points;
  final List<AppRouteMapBuildingData> buildings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppRouteMap(
          buildings: buildings,
          points: [
            for (final point in points)
              AppRouteMapPointData(
                  number: point.number,
                  position: point.mapPosition,
                  state: point.state),
          ],
        ),
        Gap.h12,
        SecurityPatrolLegendWidget(points: points),
      ],
    );
  }
}
