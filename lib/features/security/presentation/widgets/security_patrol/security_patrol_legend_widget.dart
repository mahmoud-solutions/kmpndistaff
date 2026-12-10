import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_legend_chip.dart';
import '../../../../../core/widgets/app_route_point_marker.dart';
import '../../../../../core/widgets/app_route_point_state.dart';
import '../../../domain/entities/security_patrol_point_entity.dart';

class SecurityPatrolLegendWidget extends StatelessWidget {
  const SecurityPatrolLegendWidget({super.key, required this.points});

  final List<SecurityPatrolPointEntity> points;

  @override
  Widget build(BuildContext context) {
    final doneCount =
        points.where((point) => point.state == AppRoutePointState.done).length;
    final remainingCount = points
        .where((point) => point.state == AppRoutePointState.remaining)
        .length;
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        AppLegendChip(
          marker: AppRoutePointMarker(
              state: AppRoutePointState.done, size: AppSizes.legendMarker),
          label: LocaleKeys.securityPatrolLegendDone
              .tr(namedArgs: {'count': ltrIsolate('$doneCount')}),
        ),
        AppLegendChip(
          marker: AppRoutePointMarker(
              state: AppRoutePointState.next, size: AppSizes.legendMarker),
          label: LocaleKeys.securityPatrolNext.tr(),
        ),
        AppLegendChip(
          marker: AppRoutePointMarker(
              state: AppRoutePointState.remaining,
              size: AppSizes.legendMarker,
              isOnCard: false),
          label: LocaleKeys.securityPatrolLegendRemaining
              .tr(namedArgs: {'count': ltrIsolate('$remainingCount')}),
        ),
      ],
    );
  }
}
