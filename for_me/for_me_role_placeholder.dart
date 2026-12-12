import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/widgets/app_empty_state.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';

class RolePlaceholderBody extends StatelessWidget {
  const RolePlaceholderBody(
      {super.key, required this.role, required this.tabIndex});

  final StaffRole role;
  final int tabIndex;

  @override
  Widget build(BuildContext context) {
    final tab = role.tabs[tabIndex];
    if (tabIndex == 0) {
      final staffName = role.staffNameKey.tr();
      final post = role.postKey.tr();
      final roleTitle = role.titleKey.tr();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTopSheet(
            child: AppHomeHeader(
              letter: firstLetter(staffName),
              greeting: LocaleKeys.commonGoodMorning
                  .tr(namedArgs: {'name': staffName.split(' ').first}),
              line: '$roleTitle • $post',
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: AppSpace.s64),
            child: AppEmptyState(
                icon: tab.icon,
                title: tab.labelKey.tr(),
                line: LocaleKeys.commonComingSoon.tr()),
          ),
        ],
      );
    }

    if (tabIndex == role.tabs.length - 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageHeader(title: LocaleKeys.commonMore.tr()),
          Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSecondaryButton(
              label: LocaleKeys.commonSignOut.tr(),
              icon: AppIcons.logOut,
              onPressed: () => context.go(AppRoutes.rolePicker),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: tab.labelKey.tr(), subtitle: role.titleKey.tr()),
        Padding(
          padding: EdgeInsets.only(top: AppSpace.s64),
          child: AppEmptyState(
              icon: tab.icon,
              title: tab.labelKey.tr(),
              line: LocaleKeys.commonComingSoon.tr()),
        ),
      ],
    );
  }
}

class RolePlaceholderScreen extends StatelessWidget {
  const RolePlaceholderScreen(
      {super.key, required this.role, required this.tabIndex});

  final StaffRole role;
  final int tabIndex;

  bool get _isDarkTab => tabIndex == 0 || tabIndex == role.tabs.length - 1;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: _isDarkTab ? AppSurface.dark : AppSurface.light,
      hasTabBar: true,
      body: RolePlaceholderBody(role: role, tabIndex: tabIndex),
    );
  }
}
