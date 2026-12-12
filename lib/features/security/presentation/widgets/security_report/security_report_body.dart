import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_bar_chart.dart';
import '../../../../../core/widgets/app_bar_chart_bar_data.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';

class SecurityReportBody extends StatelessWidget {
  const SecurityReportBody(
      {super.key,
      required this.periods,
      required this.bars,
      required this.facts,
      this.selectedIndex = 0,
      this.onPeriodSelected});

  final List<String> periods;
  final List<AppBarChartBarData> bars;
  final List<AppFactData> facts;
  final int selectedIndex;
  final ValueChanged<int>? onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSegmentedControl(
              labels: periods,
              initialIndex: selectedIndex,
              onSelected: onPeriodSelected),
          Gap.h16,
          AppBarChart(
              title: LocaleKeys.securityReportEntriesByHour.tr(), bars: bars),
          Gap.h12,
          AppCard(child: AppFactList(facts: facts)),
        ],
      ),
    );
  }
}
