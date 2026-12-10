import 'package:flutter/widgets.dart';

import 'app_route_point_state.dart';

class AppRouteMapPointData {
  const AppRouteMapPointData(
      {required this.number, required this.position, required this.state});

  final int number;
  final Offset position;
  final AppRoutePointState state;
}
