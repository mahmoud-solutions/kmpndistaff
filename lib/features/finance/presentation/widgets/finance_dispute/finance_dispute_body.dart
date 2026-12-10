import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/theme/app_icons.dart';
import 'finance_dispute_card_widget.dart';

class FinanceDisputeBody extends StatelessWidget {
  const FinanceDisputeBody({
    super.key,
    required this.title,
    required this.residentName,
    required this.residentText,
    required this.decisions,
    this.initialDecisionIndex = 0,
    this.onDecisionSelected,
    this.newAmountController,
    this.newAmountLabel,
    this.noteController,
    this.noteLabel,
  });

  final String title;
  final String residentName;
  final String residentText;
  final List<AppChoiceData> decisions;
  final int initialDecisionIndex;
  final ValueChanged<int>? onDecisionSelected;
  final TextEditingController? newAmountController;
  final String? newAmountLabel;
  final TextEditingController? noteController;
  final String? noteLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinanceDisputeCardWidget(
              title: title,
              residentName: residentName,
              residentText: residentText),
          Gap.h24,
          Text(LocaleKeys.financeDisputeDecision.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
            options: decisions,
            initialIndex: initialDecisionIndex,
            onSelected: onDecisionSelected,
          ),
          if (newAmountController != null) ...[
            Gap.h12,
            AppTextField(
              label: newAmountLabel ?? LocaleKeys.financeDisputeReduce.tr(),
              icon: AppIcons.percent,
              controller: newAmountController,
              keyboardType: TextInputType.number,
            ),
          ],
          if (noteController != null) ...[
            Gap.h12,
            AppTextField(
              label: noteLabel ?? LocaleKeys.financeDisputeDecision.tr(),
              icon: AppIcons.messageSquare,
              controller: noteController,
            ),
          ],
        ],
      ),
    );
  }
}
