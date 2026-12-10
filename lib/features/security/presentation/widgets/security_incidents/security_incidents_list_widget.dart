import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/security_incident_entity.dart';

class SecurityIncidentsListWidget extends StatelessWidget {
  const SecurityIncidentsListWidget(
      {super.key, required this.incidents, this.onIncidentPressed});

  final List<SecurityIncidentEntity> incidents;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final incident in incidents)
          AppListRowCard(
            icon: incident.icon,
            title: incident.title,
            subtitle: LocaleKeys.securityIncidentsReportedBy
                .tr(namedArgs: {'name': incident.reporterName}),
            trailing:
                AppRowTimeTrailing(time: formatClock(incident.reportedAt)),
            onTap: onIncidentPressed == null
                ? null
                : () => onIncidentPressed!(incident),
          ),
      ],
    );
  }
}
