import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../helpers/helper_functions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_bar_chart_bar_data.dart';

class AppBarChartBar extends StatelessWidget {
  const AppBarChartBar(
      {super.key,
      required this.data,
      required this.fraction,
      required this.isPeak});

  final AppBarChartBarData data;
  final double fraction;
  final bool isPeak;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topRadius = Radius.circular(AppSizes.chartBarRadius);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppSizes.chartArea,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isPeak)
                Text(
                  data.peakLabel ?? ltrIsolate('${data.value}'),
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.labelStrong.tint(palette.text),
                ),
              Flexible(
                child: FractionallySizedBox(
                  heightFactor: fraction,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isPeak ? AppColors.lime : palette.text,
                      borderRadius: BorderRadius.only(
                          topLeft: topRadius, topRight: topRadius),
                      border: isPeak
                          ? Border.all(color: AppColors.ink, width: 2)
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap.h8,
        Text(
          data.showsLabel ? data.label : '',
          maxLines: 1,
          softWrap: false,
          style: AppTextStyles.secondary.tint(palette.textSecondary),
        ),
      ],
    );
  }
}
