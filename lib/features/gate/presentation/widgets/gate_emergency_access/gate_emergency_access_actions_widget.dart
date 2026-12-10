import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GateEmergencyAccessActionsWidget extends StatelessWidget {
  const GateEmergencyAccessActionsWidget({
    super.key,
    required this.tenantName,
    this.onApprovePressed,
    this.onRefusePressed,
  });

  final String tenantName;
  final VoidCallback? onApprovePressed;
  final VoidCallback? onRefusePressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: LocaleKeys.gateEmergencyAccessHint
          .tr(namedArgs: {'name': tenantName}),
      secondary: AppSecondaryButton(
        label: LocaleKeys.gateEmergencyAccessRefuse.tr(),
        icon: AppIcons.x,
        onPressed: onRefusePressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateEmergencyAccessApprove.tr(),
        icon: AppIcons.keyRound,
        onPressed: onApprovePressed,
      ),
    );
  }
}
