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

class FinanceInvoicesScreen extends StatelessWidget {
  const FinanceInvoicesScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.financeInvoicesDue.tr(),
        LocaleKeys.financeInvoicesOverdue.tr(),
        LocaleKeys.financeInvoicesPaid.tr(),
      ];

  List<FinanceAmountRowEntity> get _invoices => [
        FinanceAmountRowEntity(
          id: 'inv-10482',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleSameh.tr(),
          line: LocaleKeys.financeSampleSamehLine.tr(),
          amount: formatMoney(4800),
        ),
        FinanceAmountRowEntity(
          id: 'inv-10377',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleRami.tr(),
          line: LocaleKeys.financeSampleRamiLine.tr(),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'inv-10211',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleLaila.tr(),
          line: LocaleKeys.financeSampleLailaLine.tr(),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'inv-10519',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleTarek.tr(),
          line: LocaleKeys.financeSampleTarekLine.tr(),
          amount: formatMoney(4800),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FinanceAmountListBodyWidget(
        title: LocaleKeys.financeInvoicesTitle.tr(),
        subtitle: LocaleKeys.financeInvoicesSubtitle.tr(),
        filters: _filters,
        initialFilterIndex: 1,
        rows: _invoices,
        onRowPressed: (invoice) =>
            context.push(FinanceRoutes.invoice(invoice.id)),
      ),
    );
  }
}
