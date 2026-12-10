import '../../../../core/result/result.dart';
import '../entities/staff_membership_entity.dart';
import '../entities/staff_membership_status.dart';

abstract interface class StaffAccessRepository {
  /// `my_staff_compounds()` — empty when the person is not staff anywhere.
  ResultFuture<List<StaffMembershipEntity>> getMyStaffMemberships();

  /// `activate_my_staff_account` — first sign-in of an invited account.
  ResultFuture<StaffMembershipStatus> activateMyStaffAccount(int compoundId);

  /// `my_capabilities` — the permission codes held in the compound.
  ResultFuture<Set<String>> getMyCapabilities(int compoundId);

  /// `my_account` — the full name in Arabic and English (either may be
  /// null).
  ResultFuture<({String? arabic, String? english})> getMyName();
}
