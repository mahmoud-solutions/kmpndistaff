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
import '../widgets/residents_block_card/residents_block_card_body.dart';

class ResidentsBlockCardScreen extends StatelessWidget {
  const ResidentsBlockCardScreen({super.key, required this.cardId});

  final String cardId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.searchX,
          title: LocaleKeys.residentsBlockCardLost.tr(),
          line: LocaleKeys.residentsBlockCardLostLine
              .tr(namedArgs: {'name': LocaleKeys.residentsSampleMonaName.tr()}),
        ),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.residentsBlockCardStolen.tr(),
          line: LocaleKeys.residentsBlockCardStolenLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleHelp,
          title: LocaleKeys.residentsBlockCardOther.tr(),
          line: LocaleKeys.residentsBlockCardOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsBlockCardTitle.tr()),
      body: ResidentsBlockCardBody(
        cardTitle: LocaleKeys.residentsBlockCardCardOf
            .tr(namedArgs: {'name': LocaleKeys.residentsSampleMonaName.tr()}),
        cardLine: LocaleKeys.residentsBlockCardAccessCardEnding
            .tr(namedArgs: {'digits': ltrIsolate('7731')}),
        reasons: _reasons,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsBlockCardHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsBlockCardBlock.tr(),
          icon: AppIcons.ban,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
