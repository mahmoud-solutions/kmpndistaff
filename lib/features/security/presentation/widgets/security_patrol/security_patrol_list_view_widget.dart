import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_route_point_state.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/security_patrol_point_entity.dart';
import 'security_patrol_point_row_widget.dart';
import 'security_patrol_summary_card_widget.dart';

class SecurityPatrolListViewWidget extends StatelessWidget {
  const SecurityPatrolListViewWidget({
    super.key,
    required this.guardName,
    required this.startedAt,
    required this.points,
  });

  final String guardName;
  final String startedAt;
  final List<SecurityPatrolPointEntity> points;

  @override
  Widget build(BuildContext context) {
    final doneCount =
        points.where((point) => point.state == AppRoutePointState.done).length;
    final nextPoint = points.firstWhere(
      (point) => point.state == AppRoutePointState.next,
      orElse: () => points.last,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecurityPatrolSummaryCardWidget(
          guardName: guardName,
          doneCount: doneCount,
          totalCount: points.length,
          startedAt: startedAt,
          nextPointName: nextPoint.place,
        ),
        Gap.h12,
        AppSpacedColumn(children: [
          for (final point in points) SecurityPatrolPointRowWidget(point: point)
        ]),
      ],
    );
  }
}
