import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';

class GateReportIssueActionsWidget extends StatelessWidget {
  const GateReportIssueActionsWidget(
      {super.key, required this.supervisorName, this.onSendPressed});

  final String supervisorName;
  final VoidCallback? onSendPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation:
          LocaleKeys.gateReportHint.tr(namedArgs: {'name': supervisorName}),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateReportSend.tr(),
        icon: AppIcons.send,
        onPressed: onSendPressed,
      ),
    );
  }
}
