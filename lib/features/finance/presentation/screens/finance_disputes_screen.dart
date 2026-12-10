import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/finance_amount_row_entity.dart';
import '../finance_routes.dart';
import '../widgets/finance_shared/finance_amount_list_body_widget.dart';

class FinanceDisputesScreen extends StatelessWidget {
  const FinanceDisputesScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.financeDisputesNew.tr(),
        LocaleKeys.financeDisputesAnswered.tr()
      ];

  List<FinanceAmountRowEntity> get _disputes => [
        FinanceAmountRowEntity(
          id: 'flat-6b-late-fee',
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleRami.tr(),
          line: LocaleKeys.financeSampleLateFeeOctober.tr(),
          amount: formatMoney(200),
        ),
        FinanceAmountRowEntity(
          id: 'villa-12-cleaning',
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleWael.tr(),
          line: LocaleKeys.financeSampleDuplicateCleaning.tr(),
          amount: formatMoney(350),
        ),
        FinanceAmountRowEntity(
          id: 'flat-3b-water',
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleNoha.tr(),
          line: LocaleKeys.financeSampleAugustWater.tr(),
          amount: formatMoney(620),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeMoreDisputes.tr()),
      body: FinanceAmountListBodyWidget(
        filters: _filters,
        rows: _disputes,
        onRowPressed: (dispute) =>
            context.push(FinanceRoutes.dispute(dispute.id)),
      ),
    );
  }
}
