import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_bar_chart_bar_data.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/security_report/security_report_body.dart';

class SecurityReportScreen extends StatelessWidget {
  const SecurityReportScreen({super.key});

  List<AppBarChartBarData> get _bars => [
        for (final (hour, value) in const [
          (6, 4),
          (7, 10),
          (8, 18),
          (9, 12),
          (10, 9),
          (11, 8),
          (12, 11),
          (13, 13),
          (14, 10),
          (15, 15),
          (16, 22)
        ])
          AppBarChartBarData(
              label: '$hour', value: value, showsLabel: hour.isEven),
      ];

  List<AppFactData> get _facts => [
        AppFactData(
            number: '128', words: LocaleKeys.securityReportFactEntries.tr()),
        AppFactData(
            number: '3',
            words: LocaleKeys.securityReportFactIncidents
                .tr(namedArgs: {'closed': ltrIsolate('1')})),
        AppFactData(
          number: LocaleKeys.commonProgress.tr(
              namedArgs: {'done': ltrIsolate('5'), 'total': ltrIsolate('6')}),
          words: LocaleKeys.securityReportFactPatrols.tr(),
        ),
        AppFactData(
          number: LocaleKeys.commonProgress.tr(
              namedArgs: {'done': ltrIsolate('6'), 'total': ltrIsolate('7')}),
          words: LocaleKeys.securityReportFactGuards.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityReportTitle.tr()),
      body: SecurityReportBody(
        periods: [
          LocaleKeys.securityReportToday.tr(),
          LocaleKeys.securityReportWeek.tr(),
          LocaleKeys.securityReportMonth.tr(),
        ],
        bars: _bars,
        facts: _facts,
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
            label: LocaleKeys.securityReportDownload.tr(),
            icon: AppIcons.download,
            onPressed: () {}),
      ),
    );
  }
}
