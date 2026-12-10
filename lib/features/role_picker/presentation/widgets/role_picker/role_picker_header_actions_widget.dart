import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_locales.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_theme_controller.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_toggle_row.dart';

class RolePickerHeaderActionsWidget extends StatelessWidget {
  const RolePickerHeaderActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic =
        context.locale.languageCode == AppLocales.arabic.languageCode;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          children: [
            AppToggleRow(
              title: LocaleKeys.commonDarkMode.tr(),
              isOn: context.isDarkMode,
              onChanged: (_) => AppThemeController.instance.toggle(),
            ),
            Gap.h8,
            AppToggleRow(
              title: LocaleKeys.commonSwitchLanguage.tr(),
              line: isArabic ? 'العربية' : 'English',
              isOn: !isArabic,
              onChanged: (isEnglish) => context.setLocale(
                  isEnglish ? AppLocales.english : AppLocales.arabic),
            ),
            Gap.h8,
            AppListRowCard(
              icon: AppIcons.palette,
              title: LocaleKeys.rolePickerComponents.tr(),
              onTap: () => context.push(AppRoutes.designComponents),
            ),
          ],
        ),
      ),
    );
  }
}
