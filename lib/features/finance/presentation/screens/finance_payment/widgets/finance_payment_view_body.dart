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
import '../../../manger/cubits/finance_payment_cubit/finance_payment_cubit.dart';
import '../../../manger/cubits/finance_payment_cubit/finance_payment_state.dart';

class FinancePaymentViewBody extends StatelessWidget {
  const FinancePaymentViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<FinancePaymentCubit, FinancePaymentState>(
      builder: (context, state) => switch (state) {
        FinancePaymentInitialState() || FinancePaymentLoadingState() =>
          const AppStatusBody.loading(),
        FinancePaymentFailureState(:final message) => AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financePaymentV2Title.tr(),
            line: message,
          ),
        FinancePaymentSuccessState(:final payment) => Padding(
            padding: AppSpace.screenHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppStatusChip(
                        icon: getPaymentStatusIcon(payment.status),
                        label: getPaymentStatusText(payment.status),
                      ),
                      Gap.h12,
                      AppLtrText(getMoneyText(payment.totalPiastres),
                          style: AppTextStyles.display.tint(palette.text)),
                      Gap.h4,
                      Text(
                        [payment.payerName, payment.unitName]
                            .whereType<String>()
                            .join(' · '),
                        style:
                            AppTextStyles.body.tint(palette.textSecondary),
                      ),
                    ],
                  ),
                ),
                Gap.h12,
                AppSpacedColumn(
                  children: [
                    if (payment.receiptNumber case final receipt?)
                      AppListRowCard(
                        icon: AppIcons.receipt,
                        title: LocaleKeys.financePaymentV2Receipt.tr(),
                        subtitle: ltrIsolate(receipt),
                        showsChevron: false,
                      ),
                    AppListRowCard(
                      icon: AppIcons.creditCard,
                      title: LocaleKeys.financePaymentV2Method.tr(),
                      subtitle: [
                        getPaymentMethodText(payment.method),
                        getPaymentPurposeText(payment.purpose),
                      ].where((part) => part.isNotEmpty).join(' · '),
                      showsChevron: false,
                    ),
                    AppListRowCard(
                      icon: AppIcons.clock,
                      title: LocaleKeys.financePaymentV2At.tr(),
                      subtitle: getDateText(
                          payment.succeededAt ?? payment.createdAt,
                          languageCode),
                      showsChevron: false,
                    ),
                    AppListRowCard(
                      icon: AppIcons.wallet,
                      title: LocaleKeys.financePaymentV2Amount.tr(),
                      subtitle: [
                        getMoneyText(payment.amountPiastres),
                        if (payment.feePiastres > 0)
                          '${LocaleKeys.financePaymentV2Fee.tr()} '
                              '${getMoneyText(payment.feePiastres)}',
                      ].join(' · '),
                      showsChevron: false,
                    ),
                  ],
                ),
                if (payment.bills.isNotEmpty) ...[
                  AppSectionHeader(
                      title: LocaleKeys.financePaymentV2Bills.tr()),
                  AppSpacedColumn(
                    children: [
                      for (final bill in payment.bills)
                        AppListRowCard(
                          icon: AppIcons.fileText,
                          title: getPaidBillTitle(bill, languageCode),
                          subtitle:
                              '${ltrIsolate(bill.number)} · '
                              '${getMoneyText(bill.amountPiastres)}',
                          showsChevron: false,
                        ),
                    ],
                  ),
                ],
                Gap.h24,
              ],
            ),
          ),
      },
    );
  }
}
