import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';

class GateRefuseReasonActionsWidget extends StatelessWidget {
  const GateRefuseReasonActionsWidget(
      {super.key, required this.residentName, this.onLogPressed});

  final String residentName;
  final VoidCallback? onLogPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation:
          LocaleKeys.gateRefuseReasonHint.tr(namedArgs: {'name': residentName}),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateResultLogRefusal.tr(),
        icon: AppIcons.check,
        onPressed: onLogPressed,
      ),
    );
  }
}
