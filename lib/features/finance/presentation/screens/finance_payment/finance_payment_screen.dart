import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import 'widgets/finance_payment_view_body.dart';

class FinancePaymentScreen extends StatelessWidget {
  const FinancePaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financePaymentV2Title.tr()),
      body: const FinancePaymentViewBody(),
    );
  }
}
