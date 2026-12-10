import 'package:equatable/equatable.dart';

import '../../../../core/roles/staff_role.dart';
import 'staff_membership_status.dart';

/// One row of `my_staff_compounds()`: where the person is staff, with
/// which roles.
class StaffMembershipEntity extends Equatable {
  const StaffMembershipEntity({
    required this.compoundId,
    required this.roles,
    required this.status,
  });

  final int compoundId;

  /// Roles the app knows, in the server's order; unknown keys are dropped.
  final List<StaffRole> roles;
  final StaffMembershipStatus status;

  @override
  List<Object?> get props => [compoundId, roles, status];
}
