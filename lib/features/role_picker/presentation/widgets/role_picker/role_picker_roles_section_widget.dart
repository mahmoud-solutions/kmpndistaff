import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/roles/staff_role_group.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_filter_chip_row.dart';
import 'role_picker_roles_list_widget.dart';

class RolePickerRolesSectionWidget extends StatefulWidget {
  const RolePickerRolesSectionWidget(
      {super.key, required this.roles, this.onRoleSelected});

  final List<StaffRole> roles;
  final ValueChanged<StaffRole>? onRoleSelected;

  @override
  State<RolePickerRolesSectionWidget> createState() =>
      _RolePickerRolesSectionWidgetState();
}

class _RolePickerRolesSectionWidgetState
    extends State<RolePickerRolesSectionWidget> {
  int _selectedIndex = 0;

  List<StaffRole> get _visibleRoles => _selectedIndex == 0
      ? widget.roles
      : widget.roles
          .where(
              (role) => role.group == StaffRoleGroup.values[_selectedIndex - 1])
          .toList();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterChipRow(
          labels: [
            LocaleKeys.commonAll.tr(),
            for (final group in StaffRoleGroup.values) group.labelKey.tr()
          ],
          selectedIndex: _selectedIndex,
          onSelected: (index) => setState(() => _selectedIndex = index),
        ),
        Gap.h16,
        RolePickerRolesListWidget(
            roles: _visibleRoles, onRoleSelected: widget.onRoleSelected),
      ],
    );
  }
}
