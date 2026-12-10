import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../finance_routes.dart';
import '../widgets/finance_issue/finance_issue_body.dart';

class FinanceIssueScreen extends StatelessWidget {
  const FinanceIssueScreen({super.key});

  static const int _count = 312;

  List<String> get _periods => [
        LocaleKeys.financeIssueMonthly.tr(),
        LocaleKeys.financeIssueQuarterly.tr(),
        LocaleKeys.financeIssueYearly.tr(),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.filePlus,
      title: LocaleKeys.financeIssueConfirmTitle
          .tr(namedArgs: {'count': '$_count'}),
      message: LocaleKeys.financeIssueConfirmLine.tr(),
      confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
      confirmIcon: AppIcons.check,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) context.go(FinanceRoutes.invoices);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeHomeIssueInvoices.tr()),
      body: FinanceIssueBody(
        periods: _periods,
        feeType: LocaleKeys.financeIssueMaintenanceFees.tr(),
        units: LocaleKeys.financeIssueAllUnits.tr(),
        dueDate: LocaleKeys.financeSampleDec1.tr(),
        facts: [
          AppFactData(
              number: ltrIsolate('$_count'),
              words: LocaleKeys.financeIssueToIssue.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(1497600)),
              words: LocaleKeys.financeIssueTotal.tr()),
        ],
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
            label: LocaleKeys.financeIssuePreview.tr(),
            icon: AppIcons.eye,
            onPressed: () {}),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeIssueIssueCount
              .tr(namedArgs: {'count': '$_count'}),
          icon: AppIcons.filePlus,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}
