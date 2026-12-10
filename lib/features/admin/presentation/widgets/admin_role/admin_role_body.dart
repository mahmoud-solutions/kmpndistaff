import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';

class AdminRoleBody extends StatelessWidget {
  const AdminRoleBody({super.key, required this.permissions});

  final List<String> permissions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(LocaleKeys.adminRolesCanDo.tr(),
                style: AppTextStyles.label.tint(context.palette.textSecondary)),
            for (final permission in permissions) ...[
              Gap.h8,
              AppSelectableToggleRow(title: permission, initialValue: true),
            ],
          ],
        ),
      ),
    );
  }
}
