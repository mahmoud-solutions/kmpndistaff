import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_section_header.dart';
import '../../../../helpers/finance_helpers.dart';
import '../../../manger/cubits/finance_issue_cubit/finance_issue_cubit.dart';
import '../../../manger/cubits/finance_issue_cubit/finance_issue_state.dart';
import 'finance_issue_chips_row_widget.dart';
import 'finance_issue_summary_widget.dart';
import 'finance_issue_units_widget.dart';

class FinanceIssueViewBody extends StatelessWidget {
  const FinanceIssueViewBody({super.key});

  Future<void> _pickDueOn(BuildContext context) async {
    final cubit = context.read<FinanceIssueCubit>();
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.form.dueOn,
      firstDate: today,
      lastDate: today.add(const Duration(days: 400)),
    );
    if (picked != null) cubit.putDueOn(picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceIssueCubit>();
    final palette = context.palette;
    return BlocBuilder<FinanceIssueCubit, FinanceIssueState>(
      builder: (context, state) {
        final form = state.form;
        return Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FinanceIssueChipsRowWidget(
                      codes: financeIssuePeriodCodes,
                      selectedCode: form.period,
                      labelOf: getPeriodText,
                      onSelected: cubit.selectPeriod,
                    ),
                    Gap.h16,
                    Text(LocaleKeys.financeIssueV2FeeType.tr(),
                        style:
                            AppTextStyles.label.tint(palette.textSecondary)),
                    Gap.h8,
                    FinanceIssueChipsRowWidget(
                      codes: financeIssueFeeTypeCodes,
                      selectedCode: form.feeType,
                      labelOf: getFeeTypeText,
                      iconOf: getFeeTypeIcon,
                      onSelected: cubit.selectFeeType,
                    ),
                  ],
                ),
              ),
              Gap.h12,
              AppListRowCard(
                icon: AppIcons.calendar,
                title: LocaleKeys.financeIssueV2DueDate.tr(),
                subtitle:
                    '${ltrIsolate(getIsoDate(form.dueOn))} · ${LocaleKeys.financeIssueV2PeriodLine.tr(namedArgs: {
                      'date': ltrIsolate(getIsoDate(getPeriodStart(
                          period: form.period, dueOn: form.dueOn))),
                    })}',
                onTap: () => _pickDueOn(context),
              ),
              AppSectionHeader(title: LocaleKeys.financeIssueV2Units.tr()),
              Row(
                children: [
                  Expanded(
                    child: AppFilterChip(
                      label: LocaleKeys.financeIssueV2AllOwners.tr(),
                      icon: AppIcons.users,
                      isSelected: form.isAllOwners,
                      onTap: () => cubit.selectAllOwners(true),
                    ),
                  ),
                  Gap.w8,
                  Expanded(
                    child: AppFilterChip(
                      label: LocaleKeys.financeIssueV2ChosenUnits.tr(),
                      icon: AppIcons.house,
                      isSelected: !form.isAllOwners,
                      onTap: () => cubit.selectAllOwners(false),
                    ),
                  ),
                ],
              ),
              if (!form.isAllOwners) ...[
                Gap.h12,
                FinanceIssueUnitsWidget(
                  form: form,
                  searchController: cubit.searchController,
                  onBuildingSelected: cubit.selectBuilding,
                  onUnitPressed: cubit.toggleUnit,
                ),
              ],
              Gap.h12,
              FinanceIssueSummaryWidget(form: form),
              Gap.h24,
            ],
          ),
        );
      },
    );
  }
}
