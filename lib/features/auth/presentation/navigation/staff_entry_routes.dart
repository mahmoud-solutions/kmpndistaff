import '../../../../core/roles/staff_role.dart';
import '../../../../core/router/app_routes.dart';

/// Where opening [role] leads: roles that work in shifts start one first
/// (`requires_shift_start` in the database), the others go straight home.
String locationToOpenRole(StaffRole role) =>
    role.requiresShiftStart ? AppRoutes.shiftStartFor(role) : role.homeLocation;

/// Where to go once the staff member's roles are known: straight to the
/// only role, or the role picker (showing only their roles) when several.
String locationAfterStaffAccessLoaded(List<StaffRole> roles) =>
    roles.length == 1 ? locationToOpenRole(roles.first) : AppRoutes.rolePicker;
