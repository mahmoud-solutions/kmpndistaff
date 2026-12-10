import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_bar_chart.dart';
import '../../../../../core/widgets/app_bar_chart_bar_data.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';

class FinanceReportsBody extends StatelessWidget {
  const FinanceReportsBody({
    super.key,
    required this.periods,
    required this.bars,
    required this.facts,
    this.initialPeriodIndex = 0,
    this.onPeriodSelected,
  });

  final List<String> periods;
  final List<AppBarChartBarData> bars;
  final List<AppFactData> facts;
  final int initialPeriodIndex;
  final ValueChanged<int>? onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: periods,
          initialIndex: initialPeriodIndex,
          onSelected: onPeriodSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBarChart(
                  title: LocaleKeys.financeReportsMonthly.tr(),
                  bars: bars,
                  followsTextDirection: true),
              Gap.h12,
              AppCard(child: AppFactList(facts: facts)),
            ],
          ),
        ),
      ],
    );
  }
}
