import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GatePatrolActionsWidget extends StatelessWidget {
  const GatePatrolActionsWidget(
      {super.key, this.onScanPressed, this.onCantFindPressed});

  final VoidCallback? onScanPressed;
  final VoidCallback? onCantFindPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: LocaleKeys.gatePatrolCantFindTag.tr(),
        icon: AppIcons.circleHelp,
        onPressed: onCantFindPressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.gatePatrolScanTag.tr(),
        icon: AppIcons.nfc,
        onPressed: onScanPressed,
      ),
    );
  }
}
