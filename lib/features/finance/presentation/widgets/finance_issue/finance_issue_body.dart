import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';
import '../../../../../core/widgets/app_text_field.dart';

class FinanceIssueBody extends StatelessWidget {
  const FinanceIssueBody({
    super.key,
    required this.periods,
    required this.feeType,
    required this.units,
    required this.dueDate,
    required this.facts,
    this.initialPeriodIndex = 0,
    this.onPeriodSelected,
    this.feeTypeController,
    this.dueDateController,
  });

  final List<String> periods;
  final String feeType;
  final String units;
  final String dueDate;
  final List<AppFactData> facts;
  final int initialPeriodIndex;
  final ValueChanged<int>? onPeriodSelected;
  final TextEditingController? feeTypeController;
  final TextEditingController? dueDateController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSelectableSegmentedControl(
                  labels: periods,
                  initialIndex: initialPeriodIndex,
                  onSelected: onPeriodSelected,
                  isOnCard: true,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.financeIssueFeeType.tr(),
                  icon: AppIcons.receipt,
                  controller: feeTypeController,
                  initialValue: feeTypeController == null ? feeType : null,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.financeIssueUnits.tr(),
                  icon: AppIcons.building,
                  initialValue: units,
                  isReadOnly: feeTypeController != null,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.financeIssueDueDate.tr(),
                  icon: AppIcons.calendar,
                  controller: dueDateController,
                  initialValue: dueDateController == null ? dueDate : null,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(child: AppFactList(facts: facts)),
        ],
      ),
    );
  }
}
