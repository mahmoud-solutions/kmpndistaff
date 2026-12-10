import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../domain/entities/gate_alert_kind.dart';

class GateAlertActionsWidget extends StatelessWidget {
  const GateAlertActionsWidget(
      {super.key, required this.kind, this.onConfirmPressed});

  final GateAlertKind kind;
  final VoidCallback? onConfirmPressed;

  @override
  Widget build(BuildContext context) {
    final isAmbulance = kind == GateAlertKind.ambulance;
    return AppPinnedActions(
      explanation: isAmbulance
          ? LocaleKeys.gateAlertAmbulanceHint.tr()
          : LocaleKeys.gateAlertLockdownHint.tr(),
      primary: AppPrimaryButton(
        label: isAmbulance
            ? LocaleKeys.gateAlertGateOpened.tr()
            : LocaleKeys.gateAlertReceived.tr(),
        icon: isAmbulance ? AppIcons.doorOpen : AppIcons.check,
        onPressed: onConfirmPressed,
      ),
    );
  }
}
