import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_dark_notice_row.dart';
import '../../../../../core/widgets/app_route_map.dart';
import '../../../../../core/widgets/app_route_map_building_data.dart';
import '../../../../../core/widgets/app_route_map_marker_data.dart';

class SecurityGuardsMapViewWidget extends StatelessWidget {
  const SecurityGuardsMapViewWidget({
    super.key,
    required this.buildings,
    required this.markers,
    required this.missingGuardName,
    this.onCallMissingPressed,
  });

  final List<AppRouteMapBuildingData> buildings;
  final List<AppRouteMapMarkerData> markers;
  final String missingGuardName;
  final VoidCallback? onCallMissingPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppRouteMap(buildings: buildings, markers: markers),
          Gap.h12,
          AppDarkNoticeRow(
            icon: AppIcons.userX,
            title: LocaleKeys.securityGuardsNotOnMapTitle
                .tr(namedArgs: {'name': missingGuardName}),
            line: LocaleKeys.securityGuardsNotOnMapLine.tr(),
            actionLabel: LocaleKeys.commonCall.tr(),
            actionIcon: AppIcons.phone,
            isActionFilled: true,
            onActionPressed: onCallMissingPressed,
          ),
        ],
      ),
    );
  }
}
