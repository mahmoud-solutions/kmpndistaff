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

class FinanceInvoiceScreen extends StatelessWidget {
  const FinanceInvoiceScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    final owner = LocaleKeys.financeSampleSamehName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeInvoiceTitle.tr()),
      body: FinanceSummaryBodyWidget(
        statusIcon: AppIcons.clockAlert,
        statusLabel: LocaleKeys.financeSampleLateDays.tr(),
        amount: formatMoney(4800),
        line: LocaleKeys.financeSampleOctoberFees.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.financeInvoiceUnit.tr(),
            value: LocaleKeys.financeSampleVilla18.tr(),
          ),
          AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.financeInvoiceOwner.tr(),
              value: owner),
          AppInfoLineData(
              icon: AppIcons.hash,
              label: LocaleKeys.financeInvoiceNumber.tr(),
              value: ltrIsolate('INV-10482')),
          AppInfoLineData(
            icon: AppIcons.bell,
            label: LocaleKeys.financeInvoiceLastReminder.tr(),
            value: LocaleKeys.financeSampleFiveDaysAgo.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.financeInvoiceHint.tr(namedArgs: {'name': owner}),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeInvoiceSendReminder.tr(),
          icon: AppIcons.bellRing,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
