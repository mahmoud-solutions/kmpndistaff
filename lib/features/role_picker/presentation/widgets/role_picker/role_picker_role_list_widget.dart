import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/roles/staff_role.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class RolePickerRoleListWidget extends StatelessWidget {
  const RolePickerRoleListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          for (final role in StaffRole.values)
            AppListRowCard(
              icon: role.icon,
              title: role.titleKey.tr(),
              subtitle: role.descriptionKey.tr(),
              onTap: () => context.go(role.homeLocation),
            ),
        ],
      ),
    );
  }
}
