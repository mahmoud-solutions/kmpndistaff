import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/admin_subscription/admin_subscription_body.dart';

class AdminSubscriptionScreen extends StatelessWidget {
  const AdminSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminSettingsSubscription.tr()),
      body: AdminSubscriptionBody(
        units: LocaleKeys.adminSubscriptionUnits
            .tr(namedArgs: {'count': ltrIsolate('312')}),
        ofPlan: LocaleKeys.adminSubscriptionOfPlan
            .tr(namedArgs: {'count': ltrIsolate('320')}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.package,
            label: LocaleKeys.adminSubscriptionPlan.tr(),
            value: LocaleKeys.adminSubscriptionBusiness.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.adminSubscriptionRenewal.tr(),
            value: LocaleKeys.adminSubscriptionJan1.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.adminSubscriptionRemaining.tr(),
            value: LocaleKeys.adminSubscriptionRemainingUnits
                .tr(namedArgs: {'count': ltrIsolate('8')}),
          ),
        ],
        limitLine: LocaleKeys.adminSubscriptionNearLimitLine
            .tr(namedArgs: {'count': ltrIsolate('320')}),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
            label: LocaleKeys.adminSubscriptionIncrease.tr(),
            icon: AppIcons.plus,
            onPressed: () {}),
      ),
    );
  }
}
