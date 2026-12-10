import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../widgets/finance_registration/finance_registration_body.dart';

class FinanceRegistrationScreen extends StatelessWidget {
  const FinanceRegistrationScreen({super.key, required this.registrationId});

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    final name = LocaleKeys.financeSampleYoussefName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeRegistrationTitle.tr()),
      body: FinanceRegistrationBody(
        letter: LocaleKeys.financeSampleYoussefLetter.tr(),
        name: name,
        line: LocaleKeys.financeRegistrationOwnerOf
            .tr(namedArgs: {'unit': LocaleKeys.financeSampleVilla31.tr()}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.keyRound,
            label: LocaleKeys.financeRegistrationUnitStatus.tr(),
            value: LocaleKeys.financeRegistrationNotHandedOver.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendarCheck,
            label: LocaleKeys.financeRegistrationInstallments.tr(),
            value: LocaleKeys.financeRegistrationPaidUntil.tr(namedArgs: {
              'month': LocaleKeys.financeSampleOctoberMonth.tr()
            }),
          ),
          AppInfoLineData(
            icon: AppIcons.wallet,
            label: LocaleKeys.financeRegistrationMaintenanceDues.tr(),
            value: LocaleKeys.financeRegistrationNone.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.financeRegistrationHint.tr(namedArgs: {'name': name}),
        secondary: AppSecondaryButton(
          label: LocaleKeys.financeRegistrationSuspend.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeRegistrationConfirm.tr(),
          icon: AppIcons.badgeCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
