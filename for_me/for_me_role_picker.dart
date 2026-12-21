import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/roles/staff_role_group.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_theme_controller.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_toggle_row.dart';
import 'package:kmpndi_staff/features/auth/presentation/cubit/staff_session_cubit.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';

/// With a backend: only the roles the server gave this staff member, and
/// picking one opens it. Without: every role, and picking one opens login.
class RolePickerScreen extends StatelessWidget {
  const RolePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppEnv.hasBackend) {
      return AppScaffold(
          body: RolePickerBody(
              onRoleSelected: (role) =>
                  context.push(AppRoutes.loginFor(role))));
    }
    return AppScaffold(
      body: RolePickerBody(
        roles: serviceLocator<StaffSessionCubit>().state.roles,
        onRoleSelected: (role) => StaffEntryNavigation.openRole(context, role),
      ),
    );
  }
}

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

class RolePickerSettingsCardWidget extends StatelessWidget {
  const RolePickerSettingsCardWidget({super.key});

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
