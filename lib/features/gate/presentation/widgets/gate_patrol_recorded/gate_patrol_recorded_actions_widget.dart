import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GatePatrolRecordedActionsWidget extends StatelessWidget {
  const GatePatrolRecordedActionsWidget(
      {super.key, this.onNextPressed, this.onIssuePressed});

  final VoidCallback? onNextPressed;
  final VoidCallback? onIssuePressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: LocaleKeys.gatePatrolIssueHere.tr(),
        icon: AppIcons.triangleAlert,
        onPressed: onIssuePressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.gatePatrolAllGoodNext.tr(),
        icon: forwardArrowIcon(context),
        onPressed: onNextPressed,
      ),
    );
  }
}
