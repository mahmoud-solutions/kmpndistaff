import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GateWaitingActionsWidget extends StatelessWidget {
  const GateWaitingActionsWidget(
      {super.key,
      required this.residentName,
      this.onCallPressed,
      this.onCancelPressed});

  final String residentName;
  final VoidCallback? onCallPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: LocaleKeys.gateWaitingHint.tr(),
      secondary: AppSecondaryButton(
        label: LocaleKeys.gateHomeCancelRequest.tr(),
        icon: AppIcons.x,
        onPressed: onCancelPressed,
      ),
      primary: AppPrimaryButton(
        label:
            LocaleKeys.gateResultCallName.tr(namedArgs: {'name': residentName}),
        icon: AppIcons.phone,
        onPressed: onCallPressed,
      ),
    );
  }
}
