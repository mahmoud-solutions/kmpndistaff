import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_bar_chart_bar_data.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/finance_reports/finance_reports_body.dart';

class FinanceReportsScreen extends StatelessWidget {
  const FinanceReportsScreen({super.key});

  List<String> get _periods => [
        LocaleKeys.financeReportsMonths6.tr(),
        LocaleKeys.financeReportsYear.tr(),
        LocaleKeys.financeReportsAllTime.tr(),
      ];

  List<AppBarChartBarData> get _bars => [
        AppBarChartBarData(
            label: LocaleKeys.financeReportsMay.tr(), value: 1080),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsJune.tr(), value: 1120),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsJuly.tr(), value: 1050),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsAugust.tr(), value: 1140),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsSeptember.tr(), value: 1170),
        AppBarChartBarData(
          label: LocaleKeys.financeReportsOctober.tr(),
          value: 1240,
          peakLabel: LocaleKeys.financeReportsMillion
              .tr(namedArgs: {'value': ltrIsolate('1.24')}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeMoreReports.tr()),
      body: FinanceReportsBody(
        periods: _periods,
        bars: _bars,
        facts: [
          AppFactData(
              number: ltrIsolate(formatThousands(1240000)),
              words: LocaleKeys.financeReportsCollectedOctober.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(186400)),
              words: LocaleKeys.financeReportsOverdue.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(12300)),
              words: LocaleKeys.financeReportsRefunded.tr()),
        ],
      ),
    );
  }
}
