import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/admin_setting_entity.dart';

class AdminSettingsBody extends StatelessWidget {
  const AdminSettingsBody(
      {super.key,
      required this.subtitle,
      required this.settings,
      this.onSettingPressed});

  final String subtitle;
  final List<AdminSettingEntity> settings;
  final ValueChanged<AdminSettingEntity>? onSettingPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.adminSettingsTitle.tr(), subtitle: subtitle),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final setting in settings)
                AppListRowCard(
                  icon: setting.icon,
                  title: setting.title,
                  subtitle: setting.line,
                  onTap: onSettingPressed == null
                      ? null
                      : () => onSettingPressed!(setting),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
