import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_multi_select_chip_wrap.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';

class ResidentsRestrictBody extends StatelessWidget {
  const ResidentsRestrictBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.reasons,
    required this.services,
    required this.initialServices,
    this.onReasonSelected,
    this.onServicesChanged,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppChoiceData> reasons;
  final List<String> services;
  final Set<int> initialServices;
  final ValueChanged<int>? onReasonSelected;
  final ValueChanged<Set<int>>? onServicesChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h24,
          Text(LocaleKeys.residentsRestrictReason.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: reasons, onSelected: onReasonSelected),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.residentsRestrictServices.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppMultiSelectChipWrap(
                    labels: services,
                    initialSelected: initialServices,
                    onChanged: onServicesChanged,
                    isOnCard: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
