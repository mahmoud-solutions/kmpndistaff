import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import 'widgets/finance_registrations_view_body.dart';

class FinanceRegistrationsScreen extends StatelessWidget {
  const FinanceRegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow:
          AppBackRow(title: LocaleKeys.financeRegistrationsTitle.tr()),
      body: const FinanceRegistrationsViewBody(),
    );
  }
}
