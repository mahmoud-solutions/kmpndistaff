import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/admin_policy/admin_policy_body.dart';

class AdminPolicyScreen extends StatelessWidget {
  const AdminPolicyScreen({super.key});

  List<String> get _limits => [
        for (final hours in [12, 24, 48])
          LocaleKeys.adminPolicyBefore
              .tr(namedArgs: {'hours': ltrIsolate('$hours')}),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminSettingsPolicy.tr()),
      body: AdminPolicyBody(
        limits: _limits,
        initialLimitIndex: 2,
        impactLine: LocaleKeys.adminPolicyImpactLine
            .tr(namedArgs: {'count': ltrIsolate('18')}),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.adminPolicySave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
