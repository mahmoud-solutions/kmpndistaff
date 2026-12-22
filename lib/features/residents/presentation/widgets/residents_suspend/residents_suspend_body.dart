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
import '../../../../../core/widgets/app_text_field.dart';

class ResidentsSuspendBody extends StatelessWidget {
  const ResidentsSuspendBody({
    super.key,
    required this.unitName,
    required this.unitLine,
    required this.reasons,
    required this.fromDate,
    required this.toDate,
    this.onReasonSelected,
    this.fromController,
    this.toController,
    this.initialReasonIndex = 0, //
    this.toHint, //
    this.onFromPressed, //
    this.onToPressed, //
  });

  final String unitName;
  final String unitLine;
  final List<AppChoiceData> reasons;
  final String fromDate;
  final String toDate;
  final ValueChanged<int>? onReasonSelected;
  final TextEditingController? fromController;
  final TextEditingController? toController;
  final int initialReasonIndex; //
  final String? toHint; //
  final VoidCallback? onFromPressed; //
  final VoidCallback? onToPressed; //

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              icon: AppIcons.building,
              title: unitName,
              subtitle: unitLine,
              showsChevron: false),
          Gap.h24,
          Text(LocaleKeys.residentsRestrictReason.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: reasons, //
              initialIndex: initialReasonIndex, //
              onSelected: onReasonSelected), //
          Gap.h12,
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.residentsSuspendFrom.tr(),
                    icon: AppIcons.calendar,
                    controller: fromController,
                    initialValue: fromController == null ? fromDate : null,
                    isLeftToRight: fromController != null,
                    isReadOnly: onFromPressed != null, //
                    onTap: onFromPressed, //
                  ),
                ),
                Gap.w8,
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.residentsSuspendTo.tr(),
                    icon: AppIcons.calendar,
                    controller: toController,
                    initialValue: toController == null ? toDate : null,
                    isLeftToRight: toController != null,
                    hint: toHint, //
                    isReadOnly: onToPressed != null, //
                    onTap: onToPressed, //
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
