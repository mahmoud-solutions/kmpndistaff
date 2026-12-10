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
import '../widgets/finance_dispute/finance_dispute_body.dart';

class FinanceDisputeScreen extends StatelessWidget {
  const FinanceDisputeScreen({super.key, required this.disputeId});

  final String disputeId;

  List<AppChoiceData> get _decisions => [
        AppChoiceData(
          icon: AppIcons.circleX,
          title: LocaleKeys.financeDisputeCancel.tr(),
          line: LocaleKeys.financeDisputeCancelLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.percent,
          title: LocaleKeys.financeDisputeReduce.tr(),
          line: LocaleKeys.financeDisputeReduceLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.ban,
          title: LocaleKeys.financeDisputeReject.tr(),
          line: LocaleKeys.financeDisputeRejectLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final resident = LocaleKeys.financeSampleRamiName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeDisputeTitle.tr()),
      body: FinanceDisputeBody(
        title: LocaleKeys.financeDisputeLateFeeTitle
            .tr(namedArgs: {'amount': formatMoney(200)}),
        residentName: resident,
        residentText: LocaleKeys.financeSampleRamiText.tr(),
        decisions: _decisions,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.financeDisputeHint.tr(namedArgs: {'name': resident}),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeDisputeSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
