import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_declare/emergency_declare_body.dart';

class EmergencyDeclareScreen extends StatelessWidget {
  const EmergencyDeclareScreen({super.key});

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.flame,
          title: LocaleKeys.emergencyDeclareFire.tr(),
          line: LocaleKeys.emergencyDeclareFireLine.tr(),
        ),
        AppChoiceData(
            icon: AppIcons.wind,
            title: LocaleKeys.emergencyDeclareGas.tr(),
            line: LocaleKeys.emergencyDeclareGasLine.tr()),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.emergencyDeclareThreat.tr(),
          line: LocaleKeys.emergencyDeclareThreatLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.emergencyDeclareOther.tr(),
          line: LocaleKeys.emergencyDeclareOtherLine.tr(),
        ),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.siren,
      title: LocaleKeys.emergencyDeclareConfirmTitle.tr(),
      message: LocaleKeys.emergencyDeclareConfirmLine.tr(),
      confirmLabel: LocaleKeys.emergencyDeclareConfirm.tr(),
      confirmIcon: AppIcons.siren,
    );
    if (isConfirmed && context.mounted) {
      context.pushReplacement(EmergencyRoutes.active);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.emergencyDeclareTitle.tr()),
      body: EmergencyDeclareBody(
        types: _types,
        initialPlace: LocaleKeys.emergencySampleBuilding5.tr(),
        initialMessage: LocaleKeys.emergencyDeclareMessageDefault.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.emergencyDeclareHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.emergencyDeclareButton.tr(),
          icon: AppIcons.siren,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}
