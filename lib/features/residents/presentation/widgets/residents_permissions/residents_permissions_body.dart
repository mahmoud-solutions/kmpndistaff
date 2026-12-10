import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../domain/entities/residents_permission_entity.dart';

class ResidentsPermissionsBody extends StatelessWidget {
  const ResidentsPermissionsBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.permissions,
    this.onPermissionChanged,
  });

  final String letter;
  final String name;
  final String line;
  final List<ResidentsPermissionEntity> permissions;
  final void Function(int index, bool value)? onPermissionChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LocaleKeys.residentsPermissionsCanDo.tr(),
                  style:
                      AppTextStyles.label.tint(context.palette.textSecondary),
                ),
                for (var i = 0; i < permissions.length; i++) ...[
                  Gap.h8,
                  AppSelectableToggleRow(
                    title: permissions[i].title,
                    line: permissions[i].line,
                    initialValue: permissions[i].isAllowed,
                    onChanged: onPermissionChanged == null
                        ? null
                        : (value) => onPermissionChanged!(i, value),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
