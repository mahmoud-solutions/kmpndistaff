import '../localization/locale_keys.dart';

enum StaffRoleGroup {
  security(LocaleKeys.rolePickerGroupSecurity),
  maintenance(LocaleKeys.rolePickerGroupMaintenance),
  residentServices(LocaleKeys.rolePickerGroupResidentServices),
  administration(LocaleKeys.rolePickerGroupAdministration);

  const StaffRoleGroup(this.labelKey);

  final String labelKey;
}
