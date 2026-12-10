import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_route_map_building_data.dart';
import '../../../../../core/widgets/app_route_map_marker_data.dart';
import '../../../../../core/widgets/app_segmented_control.dart';
import '../../../domain/entities/security_guard_entity.dart';
import 'security_guards_list_view_widget.dart';
import 'security_guards_map_view_widget.dart';

class SecurityGuardsBody extends StatelessWidget {
  const SecurityGuardsBody({
    super.key,
    required this.guardsCount,
    required this.isMapView,
    required this.filters,
    required this.guards,
    required this.buildings,
    required this.markers,
    required this.missingGuardName,
    this.onViewChanged,
    this.onGuardPressed,
  });

  final int guardsCount;
  final bool isMapView;
  final List<String> filters;
  final List<SecurityGuardEntity> guards;
  final List<AppRouteMapBuildingData> buildings;
  final List<AppRouteMapMarkerData> markers;
  final String missingGuardName;
  final ValueChanged<int>? onViewChanged;
  final ValueChanged<SecurityGuardEntity>? onGuardPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.securityGuardsTitle.tr(),
          subtitle: LocaleKeys.securityGuardsSubtitle
              .tr(namedArgs: {'count': ltrIsolate('$guardsCount')}),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSegmentedControl(
            labels: [
              LocaleKeys.securityPatrolList.tr(),
              LocaleKeys.securityPatrolMap.tr()
            ],
            selectedIndex: isMapView ? 1 : 0,
            onSelected: onViewChanged,
          ),
        ),
        Gap.h12,
        isMapView
            ? SecurityGuardsMapViewWidget(
                buildings: buildings,
                markers: markers,
                missingGuardName: missingGuardName)
            : SecurityGuardsListViewWidget(
                filters: filters,
                guards: guards,
                onGuardPressed: onGuardPressed),
      ],
    );
  }
}
