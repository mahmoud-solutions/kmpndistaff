import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_fact_data.dart';
import 'app_ltr_text.dart';

class AppFactList extends StatelessWidget {
  const AppFactList({super.key, required this.facts});

  final List<AppFactData> facts;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < facts.length; i++) ...[
          if (i > 0) Gap.h12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AppLtrText(facts[i].number,
                  style: AppTextStyles.factNumber.tint(palette.text)),
              Gap.w8,
              Flexible(
                  child: Text(facts[i].words,
                      style: AppTextStyles.body.tint(palette.textSecondary))),
            ],
          ),
        ],
      ],
    );
  }
}
