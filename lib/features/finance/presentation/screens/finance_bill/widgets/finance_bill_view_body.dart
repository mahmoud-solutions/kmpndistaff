import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_ltr_text.dart';
import '../../../../../../core/widgets/app_section_header.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../../../core/widgets/app_status_chip.dart';
import '../../../../helpers/finance_helpers.dart';
import '../../../manger/cubits/finance_bill_cubit/finance_bill_cubit.dart';
import '../../../manger/cubits/finance_bill_cubit/finance_bill_state.dart';

class FinanceBillViewBody extends StatelessWidget {
  const FinanceBillViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<FinanceBillCubit, FinanceBillState>(
      builder: (context, state) {
        if (state is FinanceBillFailureState) {
          return AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financeBillV2Title.tr(),
            line: state.message,
          );
        }
        final bill = state.bill;
        if (bill == null) return const AppStatusBody.loading();
        return Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppStatusChip(
                        icon: getBillStatusIcon(bill),
                        label: getBillStatusText(bill)),
                    Gap.h12,
                    AppLtrText(getMoneyText(bill.balancePiastres),
                        style: AppTextStyles.display.tint(palette.text)),
                    Gap.h4,
                    Text(
                      getLocalizedText(
                          arabic: bill.titleAr,
                          english: bill.titleEn,
                          languageCode: languageCode),
                      style: AppTextStyles.body.tint(palette.textSecondary),
                    ),
                  ],
                ),
              ),
              Gap.h12,
              AppSpacedColumn(
                children: [
                  AppListRowCard(
                    icon: AppIcons.hash,
                    title: LocaleKeys.financeBillV2Number.tr(),
                    subtitle: ltrIsolate(bill.number),
                    showsChevron: false,
                  ),
                  if (bill.unitName case final unitName?)
                    AppListRowCard(
                      icon: AppIcons.house,
                      title: LocaleKeys.financeBillV2Unit.tr(),
                      subtitle: unitName,
                      showsChevron: false,
                    ),
                  AppListRowCard(
                    icon: AppIcons.calendar,
                    title: LocaleKeys.financeBillV2Period.tr(),
                    subtitle: getBillPeriodText(bill),
                    showsChevron: false,
                  ),
                  if (bill.dueOn case final dueOn?)
                    AppListRowCard(
                      icon: AppIcons.clock,
                      title: LocaleKeys.financeBillV2DueOn.tr(),
                      subtitle: ltrIsolate(dueOn),
                      showsChevron: false,
                    ),
                  AppListRowCard(
                    icon: AppIcons.wallet,
                    title: LocaleKeys.financeBillV2Amount.tr(),
                    subtitle: getMoneyText(bill.amountPiastres),
                    showsChevron: false,
                  ),
                  if (bill.hasOpenDispute)
                    AppListRowCard(
                      icon: AppIcons.messageSquareWarning,
                      title: LocaleKeys.financeBillV2DisputeOpen.tr(),
                      showsChevron: false,
                    ),
                ],
              ),
              if (bill.lines.isNotEmpty) ...[
                AppSectionHeader(title: LocaleKeys.financeBillV2Lines.tr()),
                AppSpacedColumn(
                  children: [
                    for (final line in bill.lines)
                      AppListRowCard(
                        icon: AppIcons.fileText,
                        title: getLocalizedText(
                            arabic: line.labelAr,
                            english: line.labelEn,
                            languageCode: languageCode),
                        subtitle: getMoneyText(line.amountPiastres),
                        showsChevron: false,
                      ),
                  ],
                ),
              ],
              if (bill.events.isNotEmpty) ...[
                AppSectionHeader(title: LocaleKeys.financeBillV2History.tr()),
                AppSpacedColumn(
                  children: [
                    for (final event in bill.events)
                      AppListRowCard(
                        icon: getBillEventIcon(event.kind),
                        title: getBillEventText(event.kind),
                        subtitle: getDateText(event.at, languageCode),
                        showsChevron: false,
                      ),
                  ],
                ),
              ],
              Gap.h24,
            ],
          ),
        );
      },
    );
  }
}
