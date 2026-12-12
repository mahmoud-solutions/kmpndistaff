import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_round_icon_button.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';
import '../../../domain/entities/security_incident_entity.dart';
import 'security_incidents_list_widget.dart';

class SecurityIncidentsBody extends StatelessWidget {
  const SecurityIncidentsBody({
    super.key,
    required this.filters,
    required this.incidents,
    this.onNewIncidentPressed,
    this.onIncidentPressed,
    this.selectedIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<SecurityIncidentEntity> incidents;
  final VoidCallback? onNewIncidentPressed;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;
  final int selectedIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.securityIncidentsTitle.tr(),
          subtitle: LocaleKeys.securityIncidentsSubtitle.tr(),
          trailingAction: AppRoundIconButton(
            icon: AppIcons.plus,
            semanticLabel: LocaleKeys.securityIncidentsNewIncident.tr(),
            isFilled: true,
            onPressed: onNewIncidentPressed,
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSelectableSegmentedControl(
                  labels: filters,
                  initialIndex: selectedIndex,
                  onSelected: onFilterSelected),
              Gap.h16,
              SecurityIncidentsListWidget(
                  incidents: incidents, onIncidentPressed: onIncidentPressed),
            ],
          ),
        ),
      ],
    );
  }
}
