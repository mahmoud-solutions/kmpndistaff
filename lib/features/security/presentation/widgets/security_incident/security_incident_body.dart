import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/security_incident_entity.dart';

class SecurityIncidentBody extends StatelessWidget {
  const SecurityIncidentBody(
      {super.key,
      required this.incident,
      required this.place,
      required this.photosLabel,
      this.statusLabel,
      this.description,
      this.extraLines = const []});

  final SecurityIncidentEntity incident;
  final String place;
  final String photosLabel;
  final String? statusLabel;
  final String? description;
  final List<AppInfoLineData> extraLines;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final time = formatClock(incident.reportedAt);
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(
              icon: AppIcons.clock,
              label: statusLabel ??
                  LocaleKeys.securityIncidentOpenSince
                      .tr(namedArgs: {'time': time}),
            ),
            Gap.h12,
            Text(incident.title, style: AppTextStyles.title.tint(palette.text)),
            Gap.h4,
            Text(
              LocaleKeys.securityIncidentReportedAt
                  .tr(namedArgs: {'name': incident.reporterName, 'time': time}),
              style: AppTextStyles.secondary.tint(palette.textSecondary),
            ),
            if (description case final text? when text.trim().isNotEmpty) ...[
              Gap.h12,
              Text(text, style: AppTextStyles.body.tint(palette.text)),
            ],
            Gap.h16,
            AppInfoList(
              lines: [
                AppInfoLineData(
                    icon: AppIcons.mapPin,
                    label: LocaleKeys.securityIncidentPlace.tr(),
                    value: place),
                if (incident.plateLetters != null)
                  AppInfoLineData(
                    icon: AppIcons.rectangleHorizontal,
                    label: LocaleKeys.securityIncidentPlate.tr(),
                    value: formatPlate(
                        incident.plateLetters!, incident.plateDigits ?? ''),
                  ),
                AppInfoLineData(
                    icon: AppIcons.images,
                    label: LocaleKeys.securityIncidentPhotos.tr(),
                    value: photosLabel),
                ...extraLines,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
