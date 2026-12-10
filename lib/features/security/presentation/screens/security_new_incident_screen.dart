import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/security_new_incident/security_new_incident_body.dart';

class SecurityNewIncidentScreen extends StatelessWidget {
  const SecurityNewIncidentScreen({super.key});

  List<String> get _types => [
        LocaleKeys.securityNewIncidentTypeSecurity.tr(),
        LocaleKeys.securityNewIncidentTypeSafety.tr(),
        LocaleKeys.securityNewIncidentTypeDamage.tr(),
        LocaleKeys.securityNewIncidentTypeFire.tr(),
      ];

  List<String> get _presets => [
        LocaleKeys.securityNewIncidentWhatCar.tr(),
        LocaleKeys.securityNewIncidentWhatPerson.tr(),
        LocaleKeys.securityNewIncidentWhatDoor.tr(),
        LocaleKeys.securityNewIncidentWhatOther.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityNewIncidentTitle.tr()),
      body: SecurityNewIncidentBody(
        types: _types,
        presets: _presets,
        duplicateLine: LocaleKeys.securityNewIncidentDuplicateLine.tr(
          namedArgs: {
            'title': LocaleKeys.securitySampleAbandonedCar.tr(),
            'time': formatClock('02:40')
          },
        ),
        initialPlace: LocaleKeys.securitySampleGate2.tr(),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.securityNewIncidentSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
