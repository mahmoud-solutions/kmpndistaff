import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../admin_routes.dart';
import '../widgets/admin_add_staff/admin_add_staff_body.dart';

class AdminAddStaffScreen extends StatelessWidget {
  const AdminAddStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminStaffAdd.tr()),
      body: AdminAddStaffBody(
        name: LocaleKeys.adminSampleAdelName.tr(),
        phone: '01155667788',
        nationalId: '28805120101234',
        isFrontCaptured: true,
        isBackCaptured: false,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.adminAddStaffHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminAddStaffNext.tr(),
          icon: forwardArrowIcon(context),
          onPressed: () => context.push(AdminRoutes.addRole),
        ),
      ),
    );
  }
}
