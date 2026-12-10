import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/finance_overdue_owner_entity.dart';
import '../widgets/finance_overdue/finance_overdue_body.dart';

class FinanceOverdueScreen extends StatelessWidget {
  const FinanceOverdueScreen({super.key});

  List<String> get _ranges => [
        LocaleKeys.financeOverdueUnder30.tr(),
        LocaleKeys.financeOverdueFrom30to90.tr(),
        LocaleKeys.financeOverdueOver90.tr(),
      ];

  String _line(num amount, int days) => LocaleKeys.financeOverdueLine.tr(
      namedArgs: {'amount': formatMoney(amount), 'days': ltrIsolate('$days')});

  List<FinanceOverdueOwnerEntity> get _owners => [
        FinanceOverdueOwnerEntity(
          id: 'flat-2c',
          letter: LocaleKeys.financeSampleLailaLetter.tr(),
          title: LocaleKeys.financeSampleLaila.tr(),
          line: _line(1800, 45),
        ),
        FinanceOverdueOwnerEntity(
          id: 'flat-6b',
          letter: LocaleKeys.financeSampleRamiLetter.tr(),
          title: LocaleKeys.financeSampleRami.tr(),
          line: _line(1800, 32),
        ),
        FinanceOverdueOwnerEntity(
          id: 'villa-9',
          letter: LocaleKeys.financeSampleKamalLetter.tr(),
          title: LocaleKeys.financeSampleKamal.tr(),
          line: _line(9600, 61),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeMoreOverdue.tr()),
      body: FinanceOverdueBody(
        ranges: _ranges,
        facts: [
          AppFactData(
              number: ltrIsolate('31'),
              words: LocaleKeys.financeOverdueUnits.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(186400)),
              words: LocaleKeys.financeOverdueTotal.tr()),
        ],
        owners: _owners,
        onRemindPressed: (_) {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.financeOverdueHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeOverdueRemindAll.tr(),
          icon: AppIcons.bellRing,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
