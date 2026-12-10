import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/residents_issue_card/residents_issue_card_body.dart';

class ResidentsIssueCardScreen extends StatelessWidget {
  const ResidentsIssueCardScreen({super.key});

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.smartphone,
          title: LocaleKeys.residentsIssueCardPhone.tr(),
          line: LocaleKeys.residentsIssueCardPhoneLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.creditCard,
          title: LocaleKeys.residentsIssueCardCard.tr(),
          line: LocaleKeys.residentsIssueCardCardLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.keyRound,
          title: LocaleKeys.residentsIssueCardFob.tr(),
          line: LocaleKeys.residentsIssueCardFobLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsCardsIssue.tr()),
      body: ResidentsIssueCardBody(
          initialResident: LocaleKeys.residentsSampleLostCardLine.tr(),
          types: _types),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsIssueCardHint
            .tr(namedArgs: {'name': LocaleKeys.residentsSampleMonaName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsIssueCardActivate.tr(),
          icon: AppIcons.badgeCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
