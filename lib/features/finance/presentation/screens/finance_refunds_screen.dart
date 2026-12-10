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

class FinanceRefundsScreen extends StatelessWidget {
  const FinanceRefundsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.financeRefundsPending.tr(),
        LocaleKeys.financeRefundsAutomatic.tr(),
        LocaleKeys.financeRefundsRejected.tr(),
      ];

  List<FinanceAmountRowEntity> get _refunds => [
        FinanceAmountRowEntity(
          id: 'delta-hall',
          icon: AppIcons.undo2,
          title: LocaleKeys.financeSampleDelta.tr(),
          line: LocaleKeys.financeSampleDeltaLine.tr(),
          amount: formatMoney(1500),
        ),
        FinanceAmountRowEntity(
          id: 'hala-padel',
          icon: AppIcons.undo2,
          title: LocaleKeys.financeSampleHala.tr(),
          line: LocaleKeys.financeSampleHalaLine.tr(),
          amount: formatMoney(300),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FinanceAmountListBodyWidget(
        title: LocaleKeys.financeRefundsTitle.tr(),
        subtitle: LocaleKeys.financeRefundsSubtitle.tr(),
        filters: _filters,
        rows: _refunds,
        onRowPressed: (row) => context.push(FinanceRoutes.refund(row.id)),
      ),
    );
  }
}
