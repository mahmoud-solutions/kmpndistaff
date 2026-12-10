import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/admin_role_entity.dart';
import '../admin_routes.dart';
import '../widgets/admin_roles/admin_roles_body.dart';

class AdminRolesScreen extends StatelessWidget {
  const AdminRolesScreen({super.key});

  String _people(int count) => LocaleKeys.adminRolesPeople
      .tr(namedArgs: {'count': ltrIsolate('$count')});

  List<AdminRoleEntity> get _roles => [
        AdminRoleEntity(
            id: 'gate',
            icon: AppIcons.scanLine,
            name: LocaleKeys.adminSampleGateOfficer.tr(),
            people: _people(6)),
        AdminRoleEntity(
          id: 'security',
          icon: AppIcons.shield,
          name: LocaleKeys.rolesSecurityTitle.tr(),
          people: LocaleKeys.adminRolesOnePerson.tr(),
        ),
        AdminRoleEntity(
          id: 'emergency',
          icon: AppIcons.heartPulse,
          name: LocaleKeys.rolesEmergencyTitle.tr(),
          people: LocaleKeys.adminRolesOnePerson.tr(),
        ),
        AdminRoleEntity(
            id: 'tech',
            icon: AppIcons.wrench,
            name: LocaleKeys.rolesTechTitle.tr(),
            people: _people(5)),
        AdminRoleEntity(
          id: 'planner',
          icon: AppIcons.calendarCog,
          name: LocaleKeys.rolesPlannerTitle.tr(),
          people: LocaleKeys.adminRolesOnePerson.tr(),
        ),
        AdminRoleEntity(
          id: 'desk',
          icon: AppIcons.inbox,
          name: LocaleKeys.rolesDeskTitle.tr(),
          people: LocaleKeys.adminRolesTwoPeople.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreRoles.tr()),
      body: AdminRolesBody(
        countLine: LocaleKeys.adminRolesCount
            .tr(namedArgs: {'count': ltrIsolate('12')}),
        roles: _roles,
        onRolePressed: (role) => context.push(AdminRoutes.role(role.id)),
      ),
    );
  }
}
