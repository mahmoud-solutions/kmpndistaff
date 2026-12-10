import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_routes.dart';

void main() {
  group('locationToOpenRole', () {
    test('a shift role starts its shift first', () {
      expect(
        locationToOpenRole(StaffRole.gate),
        AppRoutes.shiftStartFor(StaffRole.gate),
      );
    });

    test('an office role goes straight to its home', () {
      expect(
        locationToOpenRole(StaffRole.finance),
        StaffRole.finance.homeLocation,
      );
    });
  });

  group('locationAfterStaffAccessLoaded', () {
    test('one role opens it directly', () {
      expect(
        locationAfterStaffAccessLoaded([StaffRole.admin]),
        StaffRole.admin.homeLocation,
      );
      expect(
        locationAfterStaffAccessLoaded([StaffRole.tech]),
        AppRoutes.shiftStartFor(StaffRole.tech),
      );
    });

    test('several roles open the role picker', () {
      expect(
        locationAfterStaffAccessLoaded([StaffRole.gate, StaffRole.security]),
        AppRoutes.rolePicker,
      );
    });
  });

  test('roles that need a shift match the database', () {
    final withShift = {
      for (final role in StaffRole.values)
        if (role.requiresShiftStart) role.path,
    };
    expect(withShift, {
      'gate',
      'security',
      'emergency',
      'tech',
      'planner',
      'followup',
      'desk',
      'facilities',
    });
  });
}
