import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../domain/entities/gate_resident_answer.dart';

class GateResidentAnswerActionsWidget extends StatelessWidget {
  const GateResidentAnswerActionsWidget({
    super.key,
    required this.answer,
    required this.residentName,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final GateResidentAnswer answer;
  final String residentName;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: switch (answer) {
        GateResidentAnswer.approved => LocaleKeys.gateResultAllowedHint
            .tr(namedArgs: {'name': residentName}),
        GateResidentAnswer.refused => LocaleKeys.gateAnswerRefusedHint.tr(),
        GateResidentAnswer.noAnswer => LocaleKeys.gateAnswerNoAnswerHint.tr(),
      },
      secondary: answer == GateResidentAnswer.noAnswer
          ? AppSecondaryButton(
              label: LocaleKeys.gateResultLogRefusal.tr(),
              icon: AppIcons.x,
              onPressed: onSecondaryPressed,
            )
          : null,
      primary: switch (answer) {
        GateResidentAnswer.approved => AppPrimaryButton(
            label: LocaleKeys.gateResultAllowEntry.tr(),
            icon: AppIcons.logIn,
            onPressed: onPrimaryPressed,
          ),
        GateResidentAnswer.refused => AppPrimaryButton(
            label: LocaleKeys.gateResultBackToScan.tr(),
            icon: AppIcons.scanLine,
            onPressed: onPrimaryPressed,
          ),
        GateResidentAnswer.noAnswer => AppPrimaryButton(
            label: LocaleKeys.gateResultCallName
                .tr(namedArgs: {'name': residentName}),
            icon: AppIcons.phone,
            onPressed: onPrimaryPressed,
          ),
      },
    );
  }
}
