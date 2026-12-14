import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_detail_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';

class PlannerDecisionBody extends StatelessWidget {
  const PlannerDecisionBody({
    super.key,
    required this.title,
    required this.note,
    required this.facts,
    required this.options,
    this.onOptionChanged,
    this.details,
  });

  final String title;
  final String note;
  final List<AppInfoLineData> facts;
  final List<AppChoiceData> options;
  final ValueChanged<int>? onOptionChanged;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.circleX,
            chipLabel: LocaleKeys.plannerHomeNotSolved.tr(),
            title: title,
            description: note,
            facts: facts,
          ),
          Gap.h24,
          Text(LocaleKeys.plannerDecisionYourDecision.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppChoiceList(choices: options, onChanged: onOptionChanged),
          if (details case final widget?) ...[Gap.h16, widget],
        ],
      ),
    );
  }
}
