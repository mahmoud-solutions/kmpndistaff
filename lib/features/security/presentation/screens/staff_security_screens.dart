import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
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
import '../helpers/security_call.dart';
import '../helpers/security_incident_texts.dart';
import '../security_routes.dart';
import '../widgets/security_guards/security_guards_list_view_widget.dart';
import '../widgets/security_handovers/security_handovers_body.dart';
import '../widgets/security_home/security_home_body.dart';

/// The servers send profile ids, not names (see the backend requests doc).
String _staffLabel(int profileId) =>
    LocaleKeys.securityBackendStaffNumber.tr(namedArgs: {'id': '$profileId'});

class StaffSecurityHomeScreen extends StatelessWidget {
  const StaffSecurityHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<(SecuritySummaryEntity, List<SecurityGuardNowEntity>)>(
      load: () => StaffCompound.run((compoundId) async {
        final summary = await serviceLocator<GetSecuritySummary>()(compoundId);
        final guards = await serviceLocator<GetGuardsNow>()(GetGuardsNowParams(
            compoundId: compoundId, filter: SecurityGuardsFilter.all));
        return summary.flatMap((s) => guards.map((g) => (s, g)));
      }),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final (summary, guards) = data;
        final late = guards.where((guard) => guard.isLate).firstOrNull;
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
            incidents: [
              for (final row in summary.recentIncidents)
                SecurityIncidentTexts.entityOf(row),
            ],
            onIncidentPressed: (incident) async {
              await context.push(SecurityRoutes.homeIncident(incident.id));
              await reload();
            },
            onLateGuardCallPressed: late == null
                ? null
                : () => callSecurityContact(context, late.phone),
            lateGuard: late == null
                ? null
                : SecurityLateGuardEntity(
                    name: late.name ?? _staffLabel(late.profileId),
                    minutesLate: late.startsAt == null
                        ? 0
                        : DateTime.now().difference(late.startsAt!).inMinutes,
                    postName: late.postName ?? '',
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

typedef _GuardLists = Map<SecurityGuardsFilter, List<SecurityGuardNowEntity>>;

/// «الحراس» with a backend. The four lists of `guards_now` (all, on gates,
/// on patrol, on break) load together once, so every chip has its count.
/// Choosing a chip only changes the [SelectionCubit]; nothing reloads.
class StaffSecurityGuardsScreen extends StatelessWidget {
  const StaffSecurityGuardsScreen({super.key});

  /// The server's role keys are the StaffRole paths.
  static String _roleTitle(String roleKey) {
    for (final role in StaffRole.values) {
      if (role.path == roleKey) return role.titleKey.tr();
    }
    return roleKey;
  }

  static String _timeOf(SecurityGuardNowEntity guard) {
    if (guard.isLate) return LocaleKeys.securityBackendNotStarted.tr();
    if (guard.isOnBreak) return LocaleKeys.securityBackendOnBreak.tr();
    return LocaleKeys.securityBackendOnDuty.tr();
  }

  /// One request per filter, sent together; the first failure wins.
  static ResultFuture<_GuardLists> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in SecurityGuardsFilter.values)
            serviceLocator<GetGuardsNow>()(
                GetGuardsNowParams(compoundId: compoundId, filter: filter)),
        ]);
        final lists = <SecurityGuardsFilter, List<SecurityGuardNowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[SecurityGuardsFilter.values[i]] =
              results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<_GuardLists>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final filter = SecurityGuardsFilter.values[filterIndex];
            final guards = lists[filter] ?? const [];
            final all = lists[SecurityGuardsFilter.all] ?? const [];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: LocaleKeys.securityGuardsTitle.tr(),
                    subtitle: LocaleKeys.securityGuardsSubtitle
                        .tr(namedArgs: {'count': ltrIsolate('${all.length}')}),
                  ),
                  SecurityGuardsListViewWidget(
                    selectedIndex: filterIndex,
                    filters: [
                      for (final each in SecurityGuardsFilter.values)
                        each.labelKey.tr(namedArgs: {
                          'count':
                              ltrIsolate('${(lists[each] ?? const []).length}'),
                        }),
                    ],
                    onFilterChanged: context.read<SelectionCubit>().select,
                    guards: [
                      for (final guard in guards)
                        SecurityGuardEntity(
                          id: '${guard.profileId}',
                          letter: firstLetter(guard.name ?? '#'),
                          name: guard.name ?? _staffLabel(guard.profileId),
                          line: [
                            _roleTitle(guard.roleKey),
                            if (guard.postName case final post?) post,
                          ].join(' · '),
                          time: _timeOf(guard),
                          isLate: guard.isLate,
                        ),
                    ],
                  ),
                  if (guards.isEmpty)
                    AppStatusBody.message(
                      icon: filter.emptyIcon,
                      title: filter.emptyKey.tr(),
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

extension on SecurityGuardsFilter {
  String get labelKey => switch (this) {
        SecurityGuardsFilter.all => LocaleKeys.securityGuardsFilterAll,
        SecurityGuardsFilter.onGates => LocaleKeys.securityGuardsFilterGates,
        SecurityGuardsFilter.onPatrol => LocaleKeys.securityGuardsFilterPatrol,
        SecurityGuardsFilter.onBreak => LocaleKeys.securityGuardsFilterBreak,
      };

  String get emptyKey => switch (this) {
        SecurityGuardsFilter.all => LocaleKeys.securityGuardsEmptyAll,
        SecurityGuardsFilter.onGates => LocaleKeys.securityGuardsEmptyGates,
        SecurityGuardsFilter.onPatrol => LocaleKeys.securityGuardsEmptyPatrol,
        SecurityGuardsFilter.onBreak => LocaleKeys.securityGuardsEmptyBreak,
      };

  IconData get emptyIcon => switch (this) {
        SecurityGuardsFilter.all => AppIcons.users,
        SecurityGuardsFilter.onGates => AppIcons.doorOpen,
        SecurityGuardsFilter.onPatrol => AppIcons.route,
        SecurityGuardsFilter.onBreak => AppIcons.coffee,
      };
}

/// «التسليمات» with a backend: `handovers`.
class StaffSecurityHandoversScreen extends StatelessWidget {
  const StaffSecurityHandoversScreen({super.key});

  static String _handoverTime(DateTime? endedAt, DateTime today) {
    if (endedAt == null) return '';
    final isToday = endedAt.year == today.year &&
        endedAt.month == today.month &&
        endedAt.day == today.day;
    if (isToday) return formatClock(clockOf(endedAt));
    return ltrIsolate('${endedAt.day}/${endedAt.month}');
  }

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
                  letter: firstLetter(handover.fromName ?? '#'),
                  fromName:
                      handover.fromName ?? _staffLabel(handover.profileId),
                  toName: handover.toName ?? handover.postName ?? '',
                  line: handover.note,
                  time: _handoverTime(handover.endedAt, today),
                  isUnread: handover.isUnread,
                ),
            ],
          ),
        );
      },
    );
  }
}
