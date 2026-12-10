import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/admin_staff_member_entity.dart';
import '../admin_routes.dart';
import '../widgets/admin_staff/admin_staff_body.dart';

class AdminStaffScreen extends StatelessWidget {
  const AdminStaffScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminStaffSecurity.tr(),
        LocaleKeys.adminStaffMaintenance.tr(),
        LocaleKeys.adminStaffOffices.tr(),
      ];

  List<AdminStaffMemberEntity> get _members => [
        AdminStaffMemberEntity(
          id: 'mahmoud-fathy',
          letter: LocaleKeys.adminSampleMahmoudLetter.tr(),
          name: LocaleKeys.adminSampleMahmoudName.tr(),
          role: LocaleKeys.adminSampleMahmoudRole.tr(),
          isOnShift: true,
        ),
        AdminStaffMemberEntity(
          id: 'hani-shawky',
          letter: LocaleKeys.adminSampleHaniLetter.tr(),
          name: LocaleKeys.adminSampleHaniName.tr(),
          role: LocaleKeys.adminSampleHaniRole.tr(),
          isOnShift: true,
        ),
        AdminStaffMemberEntity(
          id: 'tamer-saleh',
          letter: LocaleKeys.adminSampleTamerLetter.tr(),
          name: LocaleKeys.adminSampleTamerName.tr(),
          role: LocaleKeys.adminSampleTamerRole.tr(),
          isOnShift: true,
        ),
        AdminStaffMemberEntity(
          id: 'mai-adel',
          letter: LocaleKeys.adminSampleMaiLetter.tr(),
          name: LocaleKeys.adminSampleMaiName.tr(),
          role: LocaleKeys.adminSampleMaiRole.tr(),
          isOnShift: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: AdminStaffBody(
        subtitle: LocaleKeys.adminStaffSubtitle.tr(
          namedArgs: {
            'count': ltrIsolate('21'),
            'compound': LocaleKeys.rolesAdminPost.tr()
          },
        ),
        filters: _filters,
        members: _members,
        onMemberPressed: (member) =>
            context.push(AdminRoutes.profile(member.id)),
        onAddPressed: () => context.push(AdminRoutes.add),
      ),
    );
  }
}
