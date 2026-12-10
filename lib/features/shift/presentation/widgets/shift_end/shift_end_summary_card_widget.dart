import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_dark_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/shift_fact_entity.dart';

class ShiftEndSummaryCardWidget extends StatelessWidget {
  const ShiftEndSummaryCardWidget(
      {super.key,
      required this.startTime,
      required this.endTime,
      required this.facts});

  final String startTime;
  final String endTime;
  final List<ShiftFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(
                icon: AppIcons.clock,
                label: formatTimeRange(startTime, endTime)),
            Gap.h12,
            Text(LocaleKeys.shiftSummaryTitle.tr(),
                style: AppTextStyles.rowTitle.tint(context.palette.text)),
            Gap.h12,
            AppFactList(facts: [
              for (final fact in facts)
                AppFactData(number: fact.number, words: fact.words)
            ]),
          ],
        ),
      ),
    );
  }
}
