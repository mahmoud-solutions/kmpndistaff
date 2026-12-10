import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../admin_routes.dart';
import '../widgets/admin_add_staff_role/admin_add_staff_role_body.dart';

class AdminAddStaffRoleScreen extends StatelessWidget {
  const AdminAddStaffRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = LocaleKeys.adminSampleAdelName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminAddStaffRoleTitle.tr()),
      body: AdminAddStaffRoleBody(
        name: name,
        role: LocaleKeys.adminSampleGateOfficer.tr(),
        placeShift: LocaleKeys.adminSampleServiceGateEvening.tr(),
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.adminAddStaffInviteHint.tr(namedArgs: {'name': name}),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminAddStaffSendInvite.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(AdminRoutes.staff),
        ),
      ),
    );
  }
}
