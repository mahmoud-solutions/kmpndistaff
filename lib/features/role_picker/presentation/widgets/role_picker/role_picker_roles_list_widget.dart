import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class RolePickerRolesListWidget extends StatelessWidget {
  const RolePickerRolesListWidget(
      {super.key, required this.roles, this.onRoleSelected});

  final List<StaffRole> roles;
  final ValueChanged<StaffRole>? onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          for (final role in roles)
            AppListRowCard(
              icon: role.icon,
              title: role.titleKey.tr(),
              subtitle: role.descriptionKey.tr(),
              onTap:
                  onRoleSelected == null ? null : () => onRoleSelected!(role),
            ),
        ],
      ),
    );
  }
}
