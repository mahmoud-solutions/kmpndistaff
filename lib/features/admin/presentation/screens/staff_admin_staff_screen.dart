import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/admin_staff_member_entity.dart';
import '../../domain/entities/staff_directory_entity.dart';
import '../../domain/usecases/get_staff_directory.dart';
import '../admin_routes.dart';
import '../widgets/admin_staff/admin_staff_body.dart';

/// «الموظفون» with a backend (`staff_list`), by group.
class StaffAdminStaffScreen extends StatefulWidget {
  const StaffAdminStaffScreen({super.key});

  @override
  State<StaffAdminStaffScreen> createState() => _StaffAdminStaffScreenState();
}

class _StaffAdminStaffScreenState extends State<StaffAdminStaffScreen> {
  static const List<String?> _groups = [
    null,
    'security',
    'maintenance',
    'offices',
  ];
  int _filterIndex = 0;

  static String _rolesOf(StaffDirectoryEntity member) => [
        for (final key in member.roles)
          for (final role in StaffRole.values)
            if (role.path == key) role.titleKey.tr(),
      ].join('، ');

  @override
  Widget build(BuildContext context) {
    final group = _groups[_filterIndex];
    return AppLoadView<List<StaffDirectoryEntity>>(
      key: ValueKey(group),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetStaffDirectory>()(
          GetStaffDirectoryParams(compoundId: compoundId, group: group),
        ),
      ),
      hasTabBar: true,
      builder: (context, staff, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminStaffBody(
              subtitle: LocaleKeys.adminStaffSubtitle.tr(namedArgs: {
                'count': ltrIsolate('${staff.length}'),
                'compound': LocaleKeys.rolesAdminPost.tr(),
              }),
              filters: [
                LocaleKeys.commonAll.tr(),
                LocaleKeys.adminStaffSecurity.tr(),
                LocaleKeys.adminStaffMaintenance.tr(),
                LocaleKeys.adminStaffOffices.tr(),
              ],
              initialFilterIndex: _filterIndex,
              onFilterSelected: (index) => setState(() => _filterIndex = index),
              members: [
                for (final member in staff)
                  AdminStaffMemberEntity(
                    id: member.staffMemberId,
                    letter: firstLetter(member.name),
                    name: member.name,
                    role: _rolesOf(member),
                    isOnShift: member.isOnDuty,
                  ),
              ],
              onMemberPressed: (member) =>
                  context.push(AdminRoutes.profile(member.id)),
              onAddPressed: () => context.push(AdminRoutes.add),
            ),
            if (staff.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.users,
                title: LocaleKeys.adminBackendNoStaff.tr(),
                line: '',
              ),
          ],
        ),
      ),
    );
  }
}
