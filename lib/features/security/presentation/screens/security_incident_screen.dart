import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_incident_entity.dart';
import '../widgets/security_incident/security_incident_actions_widget.dart';
import '../widgets/security_incident/security_incident_body.dart';
import '../widgets/security_incident/security_incident_close_sheet_widget.dart';

class SecurityIncidentScreen extends StatelessWidget {
  const SecurityIncidentScreen(
      {super.key, required this.incidentId, this.autoOpenCloseSheet = false});

  final String incidentId;
  final bool autoOpenCloseSheet;

  SecurityIncidentEntity get _incident => SecurityIncidentEntity(
        id: incidentId,
        icon: AppIcons.car,
        title: LocaleKeys.securitySampleAbandonedCar.tr(),
        reporterName: LocaleKeys.securitySampleHossamName.tr(),
        reportedAt: '02:40',
        plateLetters: LocaleKeys.securitySamplePlateLetters.tr(),
        plateDigits: '9087',
      );

  void _openCloseSheet(BuildContext context) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => SecurityIncidentCloseSheetWidget(
        onClosePressed: () {
          Navigator.pop(sheetContext);
          context.pop();
        },
        onCancelPressed: () => Navigator.pop(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final incident = _incident;
    if (autoOpenCloseSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _openCloseSheet(context);
      });
    }
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityIncidentTitle.tr()),
      body: SecurityIncidentBody(
        incident: incident,
        place: LocaleKeys.securitySamplePlace.tr(),
        photosLabel: LocaleKeys.securitySampleTwoPhotos.tr(),
      ),
      pinned: SecurityIncidentActionsWidget(
        reporterName: incident.reporterName,
        reporterFirstName: LocaleKeys.securitySampleHossamFirst.tr(),
        onCallPressed: () {},
        onCameraPressed: () {},
        onClosePressed: () => _openCloseSheet(context),
      ),
    );
  }
}
