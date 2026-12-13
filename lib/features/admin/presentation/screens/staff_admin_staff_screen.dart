import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/load_all.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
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
class StaffAdminStaffScreen extends StatelessWidget {
  const StaffAdminStaffScreen({super.key});

  static const List<String?> _groups = [
    null,
    'security',
    'maintenance',
    'offices',
  ];
  static String _rolesOf(StaffDirectoryEntity member) => [
        for (final key in member.roles)
          for (final role in StaffRole.values)
            if (role.path == key) role.titleKey.tr(),
      ].join('، ');

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<List<StaffDirectoryEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final group in _groups)
            serviceLocator<GetStaffDirectory>()(
              GetStaffDirectoryParams(compoundId: compoundId, group: group),
            ),
        ]),
      ),
      hasTabBar: true,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final staff = lists[filterIndex];
            final labels = [
              LocaleKeys.commonAll.tr(),
              LocaleKeys.adminStaffSecurity.tr(),
              LocaleKeys.adminStaffMaintenance.tr(),
              LocaleKeys.adminStaffOffices.tr(),
            ];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminStaffBody(
                    subtitle: LocaleKeys.adminStaffSubtitle.tr(namedArgs: {
                      'count': ltrIsolate('${lists.first.length}'),
                      'compound': LocaleKeys.rolesAdminPost.tr(),
                    }),
                    filters: [
                      for (var i = 0; i < labels.length; i++)
                        '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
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
                    onMemberPressed: (member) async {
                      await context.push(AdminRoutes.profile(member.id));
                      await reload();
                    },
                    onAddPressed: () async {
                      await context.push(AdminRoutes.add);
                      await reload();
                    },
                  ),
                  if (staff.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.users,
                      title: LocaleKeys.adminBackendNoStaff.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
