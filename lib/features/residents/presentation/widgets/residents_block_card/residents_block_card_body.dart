import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';

class ResidentsBlockCardBody extends StatelessWidget {
  const ResidentsBlockCardBody({
    super.key,
    required this.cardTitle,
    required this.cardLine,
    required this.reasons,
    this.onReasonSelected,
    this.onReplacementChanged,
  });

  final String cardTitle;
  final String cardLine;
  final List<AppChoiceData> reasons;
  final ValueChanged<int>? onReasonSelected;
  final ValueChanged<bool>? onReplacementChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              icon: AppIcons.creditCard,
              title: cardTitle,
              subtitle: cardLine,
              showsChevron: false),
          Gap.h24,
          Text(LocaleKeys.residentsRestrictReason.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: reasons, onSelected: onReasonSelected),
          Gap.h12,
          AppCard(
            child: AppSelectableToggleRow(
              title: LocaleKeys.residentsBlockCardReplacement.tr(),
              line: LocaleKeys.residentsBlockCardReplacementLine.tr(),
              initialValue: true,
              onChanged: onReplacementChanged,
            ),
          ),
        ],
      ),
    );
  }
}
