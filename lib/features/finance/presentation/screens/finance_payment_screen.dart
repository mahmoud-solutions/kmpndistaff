import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/finance_shared/finance_summary_body_widget.dart';

class FinancePaymentScreen extends StatelessWidget {
  const FinancePaymentScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financePaymentTitle.tr()),
      body: FinanceSummaryBodyWidget(
        statusIcon: AppIcons.circleCheck,
        statusLabel: LocaleKeys.financePaymentSucceeded.tr(),
        amount: formatMoney(4800),
        line: LocaleKeys.financeSampleOctoberFees.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.financePaymentResident.tr(),
            value: LocaleKeys.financeSampleOmar.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.creditCard,
            label: LocaleKeys.financePaymentMethod.tr(),
            value: LocaleKeys.financePaymentCardEnding.tr(
              namedArgs: {'digits': ltrIsolate('4821')},
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.financePaymentTime.tr(),
            value: LocaleKeys.financePaymentTodayAt.tr(
              namedArgs: {'time': formatClock('10:42')},
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.hash,
            label: LocaleKeys.financePaymentReference.tr(),
            value: ltrIsolate('PAY-77812'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.financePaymentHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.financePaymentSendReceipt.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
