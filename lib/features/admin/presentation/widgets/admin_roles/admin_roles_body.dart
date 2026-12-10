import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/admin_role_entity.dart';

class AdminRolesBody extends StatelessWidget {
  const AdminRolesBody(
      {super.key,
      required this.countLine,
      required this.roles,
      this.onRolePressed});

  final String countLine;
  final List<AdminRoleEntity> roles;
  final ValueChanged<AdminRoleEntity>? onRolePressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(countLine,
              style:
                  AppTextStyles.secondary.tint(context.palette.textSecondary)),
          Gap.h12,
          AppSpacedColumn(
            children: [
              for (final role in roles)
                AppListRowCard(
                  icon: role.icon,
                  title: role.name,
                  subtitle: role.people,
                  onTap:
                      onRolePressed == null ? null : () => onRolePressed!(role),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
