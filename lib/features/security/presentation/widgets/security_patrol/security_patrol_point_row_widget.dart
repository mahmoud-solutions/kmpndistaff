import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_ink_chip.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_route_point_marker.dart';
import '../../../../../core/widgets/app_route_point_state.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../domain/entities/security_patrol_point_entity.dart';

class SecurityPatrolPointRowWidget extends StatelessWidget {
  const SecurityPatrolPointRowWidget({super.key, required this.point});

  final SecurityPatrolPointEntity point;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      leading: AppRoutePointMarker(
          state: point.state, number: point.number, size: AppSizes.avatar),
      title: point.place,
      subtitle: point.checkFor,
      showsChevron: false,
      trailing: switch (point.state) {
        AppRoutePointState.done =>
          AppRowTimeTrailing(time: formatClock(point.time ?? '')),
        AppRoutePointState.next =>
          AppInkChip(label: LocaleKeys.securityPatrolNext.tr()),
        AppRoutePointState.remaining => null,
      },
    );
  }
}
