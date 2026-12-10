import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/finance_amount_row_entity.dart';
import '../finance_routes.dart';
import '../widgets/finance_shared/finance_amount_list_body_widget.dart';

class FinancePaymentsScreen extends StatelessWidget {
  const FinancePaymentsScreen({super.key});

  List<String> get _filters =>
      [LocaleKeys.commonToday.tr(), LocaleKeys.financePaymentsWeek.tr()];

  List<FinanceAmountRowEntity> get _payments => [
        FinanceAmountRowEntity(
          id: 'pay-77812',
          icon: AppIcons.creditCard,
          title: LocaleKeys.financeSampleOmar.tr(),
          line: LocaleKeys.financeSampleBankCardAt
              .tr(namedArgs: {'time': formatClock('10:42')}),
          amount: formatMoney(4800),
        ),
        FinanceAmountRowEntity(
          id: 'pay-77809',
          icon: AppIcons.smartphone,
          title: LocaleKeys.financeSampleMona.tr(),
          line: LocaleKeys.financeSampleWalletAt
              .tr(namedArgs: {'time': formatClock('09:15')}),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'pay-77801',
          icon: AppIcons.creditCard,
          title: LocaleKeys.financeSampleSara.tr(),
          line: LocaleKeys.financeSampleBankCardAt
              .tr(namedArgs: {'time': formatClock('08:30')}),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'pay-77798',
          icon: AppIcons.smartphone,
          title: LocaleKeys.financeSampleHala.tr(),
          line: LocaleKeys.financeSamplePadelAt
              .tr(namedArgs: {'time': formatClock('08:05')}),
          amount: formatMoney(300),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FinanceAmountListBodyWidget(
        title: LocaleKeys.financePaymentsTitle.tr(),
        subtitle: LocaleKeys.financePaymentsSubtitle.tr(),
        filters: _filters,
        rows: _payments,
        onRowPressed: (row) => context.push(FinanceRoutes.payment(row.id)),
      ),
    );
  }
}
