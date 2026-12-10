import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/roles/staff_role.dart';
import '../../domain/entities/staff_access_entity.dart';

enum StaffSessionStatus { unknown, loading, ready, failure, signedOut }

class StaffSessionState extends Equatable {
  const StaffSessionState({
    this.status = StaffSessionStatus.unknown,
    this.access,
    this.selectedRole,
    this.failure,
  });

  final StaffSessionStatus status;

  /// Compound, roles and permission codes; set when [status] is ready.
  final StaffAccessEntity? access;

  /// The role the staff member is working as now.
  final StaffRole? selectedRole;
  final Failure? failure;

  List<StaffRole> get roles => access?.roles ?? const [];

  @override
  List<Object?> get props => [status, access, selectedRole, failure];
}
