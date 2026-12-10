import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_guard_entity.dart';
import '../../domain/entities/security_handover_entity.dart';
import '../../domain/entities/security_late_guard_entity.dart';
import '../../domain/usecases/get_guards_now.dart';
import '../../domain/usecases/get_handovers.dart';
import '../../domain/usecases/get_security_summary.dart';
import '../security_routes.dart';
import '../widgets/security_guards/security_guards_list_view_widget.dart';
import '../widgets/security_handovers/security_handovers_body.dart';
import '../widgets/security_home/security_home_body.dart';

/// The servers send profile ids, not names (see the backend requests doc).
String _staffLabel(int profileId) =>
    LocaleKeys.securityBackendStaffNumber.tr(namedArgs: {'id': '$profileId'});

/// The supervisor's home with a backend (`security_home`). The incidents
/// list stays empty until the backend has one.
class StaffSecurityHomeScreen extends StatelessWidget {
  const StaffSecurityHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<SecuritySummaryEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetSecuritySummary>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, summary, reload) {
        final lateIds = summary.lateGuardProfileIds;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: SecurityHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.rolesSecurityTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleName: LocaleKeys.rolesSecurityTitle.tr(),
            postName: LocaleKeys.rolesSecurityPost.tr(),
            openIncidentsCount: summary.openIncidentsCount,
            patrolDoneCount: summary.patrolDoneCount,
            patrolTotalCount: summary.patrolTotalCount,
            incidents: const [],
            lateGuard: lateIds.isEmpty
                ? null
                : SecurityLateGuardEntity(
                    name: _staffLabel(lateIds.first),
                    minutesLate: 15,
                    postName: '',
                  ),
            onOpenIncidentsPressed: () => context.go(SecurityRoutes.incidents),
            onPatrolPressed: () => context.go(SecurityRoutes.patrols),
            onViewAllPressed: () => context.go(SecurityRoutes.incidents),
            onShortcutPressed: (index) => context.push(switch (index) {
              0 => SecurityRoutes.cameras,
              1 => SecurityRoutes.gates,
              2 => SecurityRoutes.handovers,
              _ => SecurityRoutes.report,
            }),
          ),
        );
      },
    );
  }
}

/// «الحراس» with a backend: `guards_now` per filter, as a list.
class StaffSecurityGuardsScreen extends StatefulWidget {
  const StaffSecurityGuardsScreen({super.key});

  @override
  State<StaffSecurityGuardsScreen> createState() =>
      _StaffSecurityGuardsScreenState();
}

class _StaffSecurityGuardsScreenState extends State<StaffSecurityGuardsScreen> {
  SecurityGuardsFilter _filter = SecurityGuardsFilter.all;

  /// The server's role keys are the StaffRole paths.
  static String _roleTitle(String roleKey) {
    for (final role in StaffRole.values) {
      if (role.path == roleKey) return role.titleKey.tr();
    }
    return roleKey;
  }

  @override
  Widget build(BuildContext context) {
    final filter = _filter;
    return AppLoadView<List<SecurityGuardNowEntity>>(
      key: ValueKey(filter),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetGuardsNow>()(
            GetGuardsNowParams(compoundId: compoundId, filter: filter)),
      ),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, guards, reload) => AppScaffold(
        hasTabBar: true,
        body: SecurityGuardsListViewWidget(
          filters: [
            for (final key in [
              LocaleKeys.securityGuardsFilterAll,
              LocaleKeys.securityGuardsFilterGates,
              LocaleKeys.securityGuardsFilterPatrol,
              LocaleKeys.securityGuardsFilterBreak,
            ])
              key.tr(namedArgs: {
                'count': ltrIsolate(
                    key == filter.labelKey ? '${guards.length}' : '·'),
              }),
          ],
          onFilterChanged: (index) =>
              setState(() => _filter = SecurityGuardsFilter.values[index]),
          guards: [
            for (final guard in guards)
              SecurityGuardEntity(
                id: '${guard.profileId}',
                letter: '#',
                name: _staffLabel(guard.profileId),
                line: _roleTitle(guard.roleKey),
                time: guard.isOnBreak
                    ? LocaleKeys.securityBackendOnBreak.tr()
                    : LocaleKeys.securityBackendOnDuty.tr(),
              ),
          ],
        ),
      ),
    );
  }
}

extension on SecurityGuardsFilter {
  String get labelKey => switch (this) {
        SecurityGuardsFilter.all => LocaleKeys.securityGuardsFilterAll,
        SecurityGuardsFilter.onGates => LocaleKeys.securityGuardsFilterGates,
        SecurityGuardsFilter.onPatrol => LocaleKeys.securityGuardsFilterPatrol,
        SecurityGuardsFilter.onBreak => LocaleKeys.securityGuardsFilterBreak,
      };
}

/// «التسليمات» with a backend: `handovers`.
class StaffSecurityHandoversScreen extends StatelessWidget {
  const StaffSecurityHandoversScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<SecurityHandoverRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetHandovers>()(compoundId)),
      backRow: AppBackRow(title: LocaleKeys.securityHandoversTitle.tr()),
      builder: (context, handovers, reload) {
        final today = DateTime.now();
        final todayCount = handovers
            .where((handover) =>
                handover.endedAt != null &&
                handover.endedAt!.year == today.year &&
                handover.endedAt!.month == today.month &&
                handover.endedAt!.day == today.day)
            .length;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.securityHandoversTitle.tr()),
          body: SecurityHandoversBody(
            todayCount: todayCount,
            handovers: [
              for (final handover in handovers)
                SecurityHandoverEntity(
                  letter: '#',
                  fromName: _staffLabel(handover.profileId),
                  toName: '',
                  line: handover.note,
                  time: handover.endedAt == null
                      ? ''
                      : formatClock(clockOf(handover.endedAt!)),
                  isUnread: handover.isUnread,
                ),
            ],
          ),
        );
      },
    );
  }
}
