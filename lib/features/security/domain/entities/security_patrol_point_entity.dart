import 'package:flutter/widgets.dart';

import '../../../../core/widgets/app_route_point_state.dart';

class SecurityPatrolPointEntity {
  const SecurityPatrolPointEntity({
    required this.number,
    required this.place,
    required this.checkFor,
    required this.state,
    required this.mapPosition,
    this.time,
  });

  final int number;
  final String place;
  final String checkFor;
  final AppRoutePointState state;
  final Offset mapPosition;
  final String? time;
}
