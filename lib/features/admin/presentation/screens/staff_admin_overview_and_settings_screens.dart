import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/admin_backend_entities.dart';
import '../../domain/entities/admin_decision_entity.dart';
import '../../domain/entities/admin_decision_kind.dart';
import '../../domain/entities/admin_role_entity.dart';
import '../../domain/entities/admin_setting_entity.dart';
import '../../domain/entities/admin_setting_kind.dart';
import '../../domain/usecases/get_admin_overview.dart';
import '../../domain/usecases/get_admin_roles.dart';
import '../../domain/usecases/get_admin_settings.dart';
import '../admin_routes.dart';
import '../widgets/admin_overview/admin_overview_body.dart';
import '../widgets/admin_role/admin_role_body.dart';
import '../widgets/admin_roles/admin_roles_body.dart';
import '../widgets/admin_settings/admin_settings_body.dart';

class StaffAdminOverviewScreen extends StatelessWidget {
  const StaffAdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<AdminOverviewEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminOverview>()(compoundId),
      ),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, overview, reload) => AppScaffold(
        surface: AppSurface.dark,
        hasTabBar: true,
        extendsBehindStatusBar: true,
        body: AdminOverviewBody(
          staffName: StaffCompound.nameOr(
            LocaleKeys.rolesAdminStaff.tr(),
            languageCode: context.locale.languageCode,
          ),
          roleLine: LocaleKeys.commonRoleLine.tr(
            namedArgs: {
              'role': LocaleKeys.rolesAdminTitle.tr(),
              'post': LocaleKeys.rolesAdminPost.tr(),
            },
          ),
          entriesToday: overview.entriesToday,
          openTasks: overview.openTasks,
          decisions: [
            for (final item in overview.needsDecision)
              AdminDecisionEntity(
                id: item.id,
                kind: item.kind.contains('shift') || item.kind.contains('cover')
                    ? AdminDecisionKind.uncoveredShift
                    : AdminDecisionKind.absence,
                icon: item.kind.contains('shift') || item.kind.contains('cover')
                    ? AppIcons.shieldAlert
                    : AppIcons.userX,
                title: item.title,
                line: item.line,
              ),
          ],
          facts: [
            AppFactData(
              number: ltrIsolate('${overview.openIncidents}'),
              words: LocaleKeys.adminOverviewOpenIncidents.tr(),
            ),
            AppFactData(
              number: ltrIsolate('${overview.guardsOnDuty}'),
              words: LocaleKeys.adminOverviewGuardsOnDuty.tr(
                namedArgs: {'total': ltrIsolate('${overview.guardsOnDuty}')},
              ),
            ),
            AppFactData(
              number: ltrIsolate('${overview.collectionPercent}%'),
              words: LocaleKeys.adminOverviewCollection.tr(),
            ),
          ],
          onDecisionPressed: (decision) => context.push(
            switch (decision.kind) {
              AdminDecisionKind.absence => AdminRoutes.overviewAttendance,
              AdminDecisionKind.uncoveredShift =>
                AdminRoutes.overviewCover(decision.id),
            },
          ),
        ),
      ),
    );
  }
}

class StaffAdminRolesScreen extends StatelessWidget {
  const StaffAdminRolesScreen({super.key});

  static IconData _iconOf(String key) {
    for (final role in StaffRole.values) {
      if (role.path == key) return role.icon;
    }
    return AppIcons.shield;
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreRoles.tr());
    final isArabic = context.locale.languageCode == 'ar';
    return AppLoadView<AdminRolesDirectoryEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminRoles>()(compoundId),
      ),
      backRow: backRow,
      builder: (context, directory, reload) => AppScaffold(
        backRow: backRow,
        body: AdminRolesBody(
          countLine: LocaleKeys.adminRolesCount.tr(
            namedArgs: {'count': ltrIsolate('${directory.roles.length}')},
          ),
          roles: [
            for (final role in directory.roles)
              AdminRoleEntity(
                id: role.key,
                icon: _iconOf(role.key),
                name: isArabic
                    ? (role.titleAr.isEmpty ? role.titleEn : role.titleAr)
                    : (role.titleEn.isEmpty ? role.titleAr : role.titleEn),
                people: role.staffCount == 1
                    ? LocaleKeys.adminRolesOnePerson.tr()
                    : role.staffCount == 2
                        ? LocaleKeys.adminRolesTwoPeople.tr()
                        : LocaleKeys.adminRolesPeople.tr(
                            namedArgs: {
                              'count': ltrIsolate('${role.staffCount}'),
                            },
                          ),
              ),
          ],
          onRolePressed: (role) => context.push(AdminRoutes.role(role.id)),
        ),
      ),
    );
  }
}

class StaffAdminRoleScreen extends StatelessWidget {
  const StaffAdminRoleScreen({super.key, required this.roleId});

  final String roleId;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return AppLoadView<AdminRolesDirectoryEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminRoles>()(compoundId),
      ),
      backRow: AppBackRow(title: LocaleKeys.adminMoreRoles.tr()),
      builder: (context, directory, reload) {
        final matching = directory.roles.where((r) => r.key == roleId);
        final role = matching.isNotEmpty ? matching.first : null;
        final roleTitle = role == null
            ? roleId
            : (isArabic
                ? (role.titleAr.isEmpty ? role.titleEn : role.titleAr)
                : (role.titleEn.isEmpty ? role.titleAr : role.titleEn));
        final permLabels = {
          for (final p in directory.permissions)
            p.code: isArabic
                ? (p.titleAr.isEmpty ? p.titleEn : p.titleAr)
                : (p.titleEn.isEmpty ? p.titleAr : p.titleEn),
        };
        final codes = role?.permissionCodes ?? const <String>[];
        return AppScaffold(
          backRow: AppBackRow(title: roleTitle),
          body: AdminRoleBody(
            permissions: [
              for (final code in codes) permLabels[code] ?? code,
            ],
          ),
        );
      },
    );
  }
}

class StaffAdminSettingsScreen extends StatelessWidget {
  const StaffAdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<AdminSettingsEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminSettings>()(compoundId),
      ),
      hasTabBar: true,
      builder: (context, settings, reload) => AppScaffold(
        hasTabBar: true,
        body: AdminSettingsBody(
          subtitle: LocaleKeys.adminSettingsSubtitle
              .tr(namedArgs: {'compound': LocaleKeys.rolesAdminPost.tr()}),
          settings: [
            AdminSettingEntity(
              kind: AdminSettingKind.facilities,
              icon: AppIcons.building2,
              title: LocaleKeys.adminSettingsFacilities.tr(),
              line: LocaleKeys.adminBackendBookingHorizon.tr(
                namedArgs: {
                  'days': ltrIsolate('${settings.bookingHorizonDays}'),
                  'limit': ltrIsolate('${settings.bookingsPerUnitWeek}'),
                },
              ),
            ),
            AdminSettingEntity(
              kind: AdminSettingKind.fees,
              icon: AppIcons.receipt,
              title: LocaleKeys.adminSettingsFees.tr(),
              line: LocaleKeys.adminBackendFeeRatesCount.tr(
                namedArgs: {
                  'count': ltrIsolate('${settings.feeRates.length}'),
                },
              ),
            ),
            AdminSettingEntity(
              kind: AdminSettingKind.policy,
              icon: AppIcons.undo2,
              title: LocaleKeys.adminSettingsPolicy.tr(),
              line: LocaleKeys.adminBackendCancellationWindow.tr(
                namedArgs: {
                  'hours':
                      ltrIsolate('${settings.cancellationFreeWindowHours}'),
                },
              ),
            ),
            AdminSettingEntity(
              kind: AdminSettingKind.subscription,
              icon: AppIcons.badgeCheck,
              title: LocaleKeys.adminSettingsSubscription.tr(),
              line: LocaleKeys.adminBackendReadOnlySettings.tr(),
            ),
          ],
          onSettingPressed: (setting) {
            switch (setting.kind) {
              case AdminSettingKind.policy:
                context.push(AdminRoutes.policy);
              case AdminSettingKind.subscription:
                context.push(AdminRoutes.subscription);
              case AdminSettingKind.gates:
              case AdminSettingKind.facilities:
              case AdminSettingKind.fees:
              case AdminSettingKind.visitorRules:
                context.showAppMessage(
                  LocaleKeys.adminBackendReadOnlySettings.tr(),
                );
            }
          },
        ),
      ),
    );
  }
}
