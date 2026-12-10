import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/admin_setting_entity.dart';
import '../../domain/entities/admin_setting_kind.dart';
import '../admin_routes.dart';
import '../widgets/admin_settings/admin_settings_body.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  List<AdminSettingEntity> get _settings => [
        AdminSettingEntity(
          kind: AdminSettingKind.gates,
          icon: AppIcons.doorOpen,
          title: LocaleKeys.adminSettingsGates.tr(),
          line: LocaleKeys.adminSettingsGatesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.facilities,
          icon: AppIcons.building2,
          title: LocaleKeys.adminSettingsFacilities.tr(),
          line: LocaleKeys.adminSettingsFacilitiesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.fees,
          icon: AppIcons.receipt,
          title: LocaleKeys.adminSettingsFees.tr(),
          line: LocaleKeys.adminSettingsFeesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.policy,
          icon: AppIcons.undo2,
          title: LocaleKeys.adminSettingsPolicy.tr(),
          line: LocaleKeys.adminSettingsPolicyLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.visitorRules,
          icon: AppIcons.users,
          title: LocaleKeys.adminSettingsVisitorRules.tr(),
          line: LocaleKeys.adminSettingsVisitorRulesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.subscription,
          icon: AppIcons.badgeCheck,
          title: LocaleKeys.adminSettingsSubscription.tr(),
          line: LocaleKeys.adminSettingsSubscriptionLine.tr(namedArgs: {
            'used': ltrIsolate('312'),
            'total': ltrIsolate('320')
          }),
        ),
      ];

  void _open(BuildContext context, AdminSettingEntity setting) {
    switch (setting.kind) {
      case AdminSettingKind.policy:
        context.push(AdminRoutes.policy);
      case AdminSettingKind.subscription:
        context.push(AdminRoutes.subscription);
      case AdminSettingKind.gates:
      case AdminSettingKind.facilities:
      case AdminSettingKind.fees:
      case AdminSettingKind.visitorRules:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: AdminSettingsBody(
        subtitle: LocaleKeys.adminSettingsSubtitle
            .tr(namedArgs: {'compound': LocaleKeys.rolesAdminPost.tr()}),
        settings: _settings,
        onSettingPressed: (setting) => _open(context, setting),
      ),
    );
  }
}
