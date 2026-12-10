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
import '../widgets/admin_role/admin_role_body.dart';

class AdminRoleScreen extends StatelessWidget {
  const AdminRoleScreen({super.key, required this.roleId});

  final String roleId;

  List<String> get _permissions => [
        LocaleKeys.adminRolesScan.tr(),
        LocaleKeys.adminRolesNewVisitor.tr(),
        LocaleKeys.adminRolesRefuse.tr(),
        LocaleKeys.adminRolesSearchResidents.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminSampleGateOfficer.tr()),
      body: AdminRoleBody(permissions: _permissions),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.adminRolesHint.tr(namedArgs: {'count': ltrIsolate('6')}),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminRolesSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
