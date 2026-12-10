import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_page_header.dart';
import 'role_picker_header_actions_widget.dart';
import 'role_picker_roles_section_widget.dart';

class RolePickerBody extends StatelessWidget {
  const RolePickerBody(
      {super.key, this.roles = StaffRole.values, this.onRoleSelected});

  /// The roles to offer; with a backend, only the staff member's own.
  final List<StaffRole> roles;
  final ValueChanged<StaffRole>? onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.rolePickerTitle.tr(),
            subtitle: LocaleKeys.rolePickerHint.tr()),
        const RolePickerHeaderActionsWidget(),
        Gap.h16,
        RolePickerRolesSectionWidget(
            roles: roles, onRoleSelected: onRoleSelected),
      ],
    );
  }
}
