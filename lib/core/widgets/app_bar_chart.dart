import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_bar_chart_bar.dart';
import 'app_bar_chart_bar_data.dart';
import 'app_card.dart';

class AppBarChart extends StatelessWidget {
  const AppBarChart(
      {super.key,
      required this.title,
      required this.bars,
      this.followsTextDirection = false});

  final String title;
  final List<AppBarChartBarData> bars;
  final bool followsTextDirection;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final maxValue =
        bars.fold<int>(0, (max, bar) => bar.value > max ? bar.value : max);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.rowTitle.tint(palette.text)),
          Gap.h16,
          Directionality(
            textDirection: followsTextDirection
                ? Directionality.of(context)
                : TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < bars.length; i++) ...[
                  if (i > 0) Gap.w8,
                  Expanded(
                    child: AppBarChartBar(
                      data: bars[i],
                      fraction: maxValue == 0 ? 0 : bars[i].value / maxValue,
                      isPeak: bars[i].value == maxValue,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
