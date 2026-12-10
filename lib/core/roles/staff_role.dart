import 'package:flutter/widgets.dart';

import '../localization/locale_keys.dart';
import '../theme/app_icons.dart';
import 'staff_role_group.dart';

class RoleTabData {
  const RoleTabData(
      {required this.labelKey, required this.icon, required this.segment});

  final String labelKey;
  final IconData icon;
  final String segment;
}

const RoleTabData _moreTab = RoleTabData(
    labelKey: LocaleKeys.tabsMore, icon: AppIcons.layoutGrid, segment: 'more');

enum StaffRole {
  gate(
    path: 'gate',
    requiresShiftStart: true,
    group: StaffRoleGroup.security,
    titleKey: LocaleKeys.rolesGateTitle,
    descriptionKey: LocaleKeys.rolesGateDescription,
    staffNameKey: LocaleKeys.rolesGateStaff,
    postKey: LocaleKeys.rolesGatePost,
    icon: AppIcons.scanLine,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsInside,
          icon: AppIcons.users,
          segment: 'inside'),
      RoleTabData(
          labelKey: LocaleKeys.tabsExpected,
          icon: AppIcons.calendarClock,
          segment: 'expected'),
      RoleTabData(
          labelKey: LocaleKeys.tabsLog, icon: AppIcons.history, segment: 'log'),
      _moreTab,
    ],
  ),
  security(
    path: 'security',
    requiresShiftStart: true,
    group: StaffRoleGroup.security,
    titleKey: LocaleKeys.rolesSecurityTitle,
    descriptionKey: LocaleKeys.rolesSecurityDescription,
    staffNameKey: LocaleKeys.rolesSecurityStaff,
    postKey: LocaleKeys.rolesSecurityPost,
    icon: AppIcons.shield,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsIncidents,
          icon: AppIcons.triangleAlert,
          segment: 'incidents'),
      RoleTabData(
          labelKey: LocaleKeys.tabsPatrols,
          icon: AppIcons.route,
          segment: 'patrols'),
      RoleTabData(
          labelKey: LocaleKeys.tabsGuards,
          icon: AppIcons.shield,
          segment: 'guards'),
      _moreTab,
    ],
  ),
  emergency(
    path: 'emergency',
    requiresShiftStart: true,
    group: StaffRoleGroup.security,
    titleKey: LocaleKeys.rolesEmergencyTitle,
    descriptionKey: LocaleKeys.rolesEmergencyDescription,
    staffNameKey: LocaleKeys.rolesEmergencyStaff,
    postKey: LocaleKeys.rolesEmergencyPost,
    icon: AppIcons.siren,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsCases,
          icon: AppIcons.heartPulse,
          segment: 'cases'),
      RoleTabData(
          labelKey: LocaleKeys.tabsLog, icon: AppIcons.history, segment: 'log'),
      _moreTab,
    ],
  ),
  tech(
    path: 'tech',
    requiresShiftStart: true,
    group: StaffRoleGroup.maintenance,
    titleKey: LocaleKeys.rolesTechTitle,
    descriptionKey: LocaleKeys.rolesTechDescription,
    staffNameKey: LocaleKeys.rolesTechStaff,
    postKey: LocaleKeys.rolesTechPost,
    icon: AppIcons.wrench,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsMyTasks,
          icon: AppIcons.listChecks,
          segment: 'tasks'),
      RoleTabData(
          labelKey: LocaleKeys.tabsSchedule,
          icon: AppIcons.calendar,
          segment: 'schedule'),
      _moreTab,
    ],
  ),
  planner(
    path: 'planner',
    requiresShiftStart: true,
    group: StaffRoleGroup.maintenance,
    titleKey: LocaleKeys.rolesPlannerTitle,
    descriptionKey: LocaleKeys.rolesPlannerDescription,
    staffNameKey: LocaleKeys.rolesPlannerStaff,
    postKey: LocaleKeys.rolesPlannerPost,
    icon: AppIcons.clipboardList,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsTasks,
          icon: AppIcons.listChecks,
          segment: 'tasks'),
      RoleTabData(
          labelKey: LocaleKeys.tabsTechnicians,
          icon: AppIcons.users,
          segment: 'technicians'),
      _moreTab,
    ],
  ),
  followup(
    path: 'followup',
    requiresShiftStart: true,
    group: StaffRoleGroup.maintenance,
    titleKey: LocaleKeys.rolesFollowupTitle,
    descriptionKey: LocaleKeys.rolesFollowupDescription,
    staffNameKey: LocaleKeys.rolesFollowupStaff,
    postKey: LocaleKeys.rolesFollowupPost,
    icon: AppIcons.star,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsRatings,
          icon: AppIcons.star,
          segment: 'ratings'),
      _moreTab,
    ],
  ),
  desk(
    path: 'desk',
    requiresShiftStart: true,
    group: StaffRoleGroup.residentServices,
    titleKey: LocaleKeys.rolesDeskTitle,
    descriptionKey: LocaleKeys.rolesDeskDescription,
    staffNameKey: LocaleKeys.rolesDeskStaff,
    postKey: LocaleKeys.rolesDeskPost,
    icon: AppIcons.package,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsDesk, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsParcels,
          icon: AppIcons.package,
          segment: 'parcels'),
      RoleTabData(
          labelKey: LocaleKeys.tabsLost,
          icon: AppIcons.archive,
          segment: 'lost'),
      _moreTab,
    ],
  ),
  facilities(
    path: 'facilities',
    requiresShiftStart: true,
    group: StaffRoleGroup.residentServices,
    titleKey: LocaleKeys.rolesFacilitiesTitle,
    descriptionKey: LocaleKeys.rolesFacilitiesDescription,
    staffNameKey: LocaleKeys.rolesFacilitiesStaff,
    postKey: LocaleKeys.rolesFacilitiesPost,
    icon: AppIcons.calendarCheck,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsToday,
          icon: AppIcons.house,
          segment: 'today'),
      RoleTabData(
          labelKey: LocaleKeys.tabsBookings,
          icon: AppIcons.calendarCheck,
          segment: 'bookings'),
      RoleTabData(
          labelKey: LocaleKeys.tabsFacilities,
          icon: AppIcons.building2,
          segment: 'facilities'),
      _moreTab,
    ],
  ),
  residents(
    path: 'residents',
    requiresShiftStart: false,
    group: StaffRoleGroup.residentServices,
    titleKey: LocaleKeys.rolesResidentsTitle,
    descriptionKey: LocaleKeys.rolesResidentsDescription,
    staffNameKey: LocaleKeys.rolesResidentsStaff,
    postKey: LocaleKeys.rolesResidentsPost,
    icon: AppIcons.users,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsInbox,
          icon: AppIcons.inbox,
          segment: 'inbox'),
      RoleTabData(
          labelKey: LocaleKeys.tabsResidents,
          icon: AppIcons.users,
          segment: 'residents'),
      RoleTabData(
          labelKey: LocaleKeys.tabsUnits,
          icon: AppIcons.building,
          segment: 'units'),
      RoleTabData(
          labelKey: LocaleKeys.tabsComplaints,
          icon: AppIcons.messageSquare,
          segment: 'complaints'),
      _moreTab,
    ],
  ),
  announcements(
    path: 'announcements',
    requiresShiftStart: false,
    group: StaffRoleGroup.administration,
    titleKey: LocaleKeys.rolesAnnouncementsTitle,
    descriptionKey: LocaleKeys.rolesAnnouncementsDescription,
    staffNameKey: LocaleKeys.rolesAnnouncementsStaff,
    postKey: LocaleKeys.rolesAnnouncementsPost,
    icon: AppIcons.megaphone,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsAnnouncements,
          icon: AppIcons.megaphone,
          segment: 'posts'),
      _moreTab,
    ],
  ),
  finance(
    path: 'finance',
    requiresShiftStart: false,
    group: StaffRoleGroup.administration,
    titleKey: LocaleKeys.rolesFinanceTitle,
    descriptionKey: LocaleKeys.rolesFinanceDescription,
    staffNameKey: LocaleKeys.rolesFinanceStaff,
    postKey: LocaleKeys.rolesFinancePost,
    icon: AppIcons.wallet,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsHome, icon: AppIcons.house, segment: 'home'),
      RoleTabData(
          labelKey: LocaleKeys.tabsInvoices,
          icon: AppIcons.fileText,
          segment: 'invoices'),
      RoleTabData(
          labelKey: LocaleKeys.tabsPayments,
          icon: AppIcons.creditCard,
          segment: 'payments'),
      RoleTabData(
          labelKey: LocaleKeys.tabsRefunds,
          icon: AppIcons.undo2,
          segment: 'refunds'),
      _moreTab,
    ],
  ),
  admin(
    path: 'admin',
    requiresShiftStart: false,
    group: StaffRoleGroup.administration,
    titleKey: LocaleKeys.rolesAdminTitle,
    descriptionKey: LocaleKeys.rolesAdminDescription,
    staffNameKey: LocaleKeys.rolesAdminStaff,
    postKey: LocaleKeys.rolesAdminPost,
    icon: AppIcons.settings,
    tabs: [
      RoleTabData(
          labelKey: LocaleKeys.tabsOverview,
          icon: AppIcons.house,
          segment: 'overview'),
      RoleTabData(
          labelKey: LocaleKeys.tabsStaff,
          icon: AppIcons.users,
          segment: 'staff'),
      RoleTabData(
          labelKey: LocaleKeys.tabsSettings,
          icon: AppIcons.settings,
          segment: 'settings'),
      _moreTab,
    ],
  );

  const StaffRole({
    required this.path,
    required this.requiresShiftStart,
    required this.group,
    required this.titleKey,
    required this.descriptionKey,
    required this.staffNameKey,
    required this.postKey,
    required this.icon,
    required this.tabs,
  });

  final String path;

  /// Must start a shift before working (`staff_roles.requires_shift_start`
  /// in the database): true for the security and maintenance roles, the
  /// front desk and facilities.
  final bool requiresShiftStart;
  final StaffRoleGroup group;
  final String titleKey;
  final String descriptionKey;
  final String staffNameKey;
  final String postKey;
  final IconData icon;
  final List<RoleTabData> tabs;

  String get homeLocation => locationOf(tabs.first);

  String get breakHomeLocation => '$homeLocation?mode=break';

  static StaffRole fromPath(String? value) => StaffRole.values
      .firstWhere((role) => role.path == value, orElse: () => StaffRole.gate);

  String locationOf(RoleTabData tab) => '/$path/${tab.segment}';
}
