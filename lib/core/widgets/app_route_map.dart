import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_route_line_painter.dart';
import 'app_route_map_building_data.dart';
import 'app_route_map_marker.dart';
import 'app_route_map_marker_data.dart';
import 'app_route_map_point_data.dart';
import 'app_route_point_marker.dart';
import 'app_route_point_state.dart';

class AppRouteMap extends StatelessWidget {
  const AppRouteMap(
      {super.key,
      required this.buildings,
      this.points = const [],
      this.markers = const []});

  final List<AppRouteMapBuildingData> buildings;
  final List<AppRouteMapPointData> points;
  final List<AppRouteMapMarkerData> markers;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(AppSpace.s16),
      child: SizedBox(
        height: AppSizes.routeMap,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            decoration: BoxDecoration(
                color: AppColors.mist, borderRadius: AppRadii.tileAll),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                final half = AppSizes.routePoint / 2;
                return Stack(
                  children: [
                    for (final building in buildings)
                      Positioned(
                        left: building.area.left * width,
                        top: building.area.top * height,
                        width: building.area.width * width,
                        height: building.area.height * height,
                        child: Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.all(AppSpace.s4),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppRadii.checkbox),
                          ),
                          child: Text(
                            building.label,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.label.tint(AppColors.ink),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: AppRouteLinePainter(
                          points: [for (final point in points) point.position],
                          color: AppColors.ink,
                          strokeWidth: AppSizes.routeLine,
                        ),
                      ),
                    ),
                    for (final point in points)
                      Positioned(
                        left: point.position.dx * width -
                            half -
                            AppSizes.routePointHalo,
                        top: point.position.dy * height -
                            half -
                            AppSizes.routePointHalo,
                        child: Container(
                          width:
                              AppSizes.routePoint + AppSizes.routePointHalo * 2,
                          height:
                              AppSizes.routePoint + AppSizes.routePointHalo * 2,
                          alignment: Alignment.center,
                          decoration: point.state == AppRoutePointState.next
                              ? BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.lime,
                                      width: AppSizes.routeLine / 2),
                                )
                              : null,
                          child: AppRoutePointMarker(
                            state: point.state,
                            number: point.number,
                            size: AppSizes.routePoint,
                            isOnCard: false,
                          ),
                        ),
                      ),
                    for (final marker in markers)
                      Positioned(
                        left: marker.position.dx * width -
                            AppSizes.routeMarkerWidth / 2,
                        top: marker.position.dy * height - half,
                        width: AppSizes.routeMarkerWidth,
                        child: AppRouteMapMarker(
                            letter: marker.letter, label: marker.label),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
