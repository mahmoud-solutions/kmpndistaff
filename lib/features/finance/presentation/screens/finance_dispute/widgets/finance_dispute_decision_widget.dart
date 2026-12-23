import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../../core/widgets/app_note_field.dart';
import '../../../../../../core/widgets/app_text_field.dart';
import '../../../../helpers/finance_helpers.dart';

class FinanceDisputeDecisionWidget extends StatelessWidget {
  const FinanceDisputeDecisionWidget({
    super.key,
    required this.selectedDecision,
    required this.balancePiastres,
    required this.amountController,
    required this.noteController,
    required this.onDecisionSelected,
  });

  final String selectedDecision;
  final int balancePiastres;
  final TextEditingController amountController;
  final TextEditingController noteController;
  final ValueChanged<String> onDecisionSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final decision in financeDisputeDecisionCodes) ...[
                if (decision != financeDisputeDecisionCodes.first) Gap.w8,
                Expanded(
                  child: AppFilterChip(
                    label: getDisputeDecisionTitle(decision),
                    icon: getDisputeDecisionIcon(decision),
                    isSelected: decision == selectedDecision,
                    isOnCard: true,
                    onTap: () => onDecisionSelected(decision),
                  ),
                ),
              ],
            ],
          ),
          Gap.h8,
          Text(getDisputeDecisionLine(selectedDecision),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          if (selectedDecision == 'reduce') ...[
            Gap.h16,
            AppTextField(
              label: LocaleKeys.financeDisputeV2NewAmount.tr(),
              hint: LocaleKeys.financeDisputeV2NewAmountHint
                  .tr(namedArgs: {'amount': getMoneyText(balancePiastres)}),
              icon: AppIcons.wallet,
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              isLeftToRight: true,
            ),
          ],
          Gap.h16,
          AppNoteField(
            label: selectedDecision == 'reject'
                ? LocaleKeys.financeDisputeV2Note.tr()
                : LocaleKeys.financeDisputeV2NoteOptional.tr(),
            controller: noteController,
            isOnCard: true,
          ),
        ],
      ),
    );
  }
}
