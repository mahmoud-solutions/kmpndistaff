import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_action_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/security_incident_entity.dart';

class SecurityHomeIncidentsSectionWidget extends StatelessWidget {
  const SecurityHomeIncidentsSectionWidget({
    super.key,
    required this.incidents,
    this.onViewAllPressed,
    this.onIncidentPressed,
  });

  final List<SecurityIncidentEntity> incidents;
  final VoidCallback? onViewAllPressed;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: LocaleKeys.securityHomeNeedsDecision.tr(),
          linkLabel: LocaleKeys.commonViewAll.tr(),
          onLinkPressed: onViewAllPressed,
        ),
        for (var i = 0; i < incidents.length; i++) ...[
          if (i > 0) Gap.h12,
          AppActionCard(
            chipIcon: AppIcons.clock,
            chipLabel: LocaleKeys.commonSince
                .tr(namedArgs: {'time': formatClock(incidents[i].reportedAt)}),
            title: incidents[i].title,
            line: incidents[i].plateLetters == null
                ? LocaleKeys.securityIncidentsReportedBy
                    .tr(namedArgs: {'name': incidents[i].reporterName})
                : LocaleKeys.securityIncidentsReportedByPlate.tr(
                    namedArgs: {
                      'name': incidents[i].reporterName,
                      'plate': formatPlate(incidents[i].plateLetters!,
                          incidents[i].plateDigits ?? ''),
                    },
                  ),
            buttonLabel: LocaleKeys.securityHomeViewIncident.tr(),
            onPressed: onIncidentPressed == null
                ? null
                : () => onIncidentPressed!(incidents[i]),
          ),
        ],
      ],
    );
  }
}
