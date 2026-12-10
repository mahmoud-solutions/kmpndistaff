import '../../../../core/roles/staff_role.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/staff_membership_entity.dart';
import '../../domain/entities/staff_membership_status.dart';

/// Row of `my_staff_compounds()`:
/// `(compound_id smallint, roles text[], status text)`.
abstract final class StaffMembershipModel {
  static StaffMembershipEntity fromJson(DataMap json) => StaffMembershipEntity(
        compoundId: json.readIntOrNull('compound_id') ?? 0,
        roles: [
          for (final key in json.readListOfStrings('roles'))
            if (_roleForKeyOrNull(key) case final role?) role,
        ],
        status: StaffMembershipStatus.fromCode(json.readStringOrNull('status')),
      );

  /// The server's role keys are the StaffRole paths; unknown keys → null.
  static StaffRole? _roleForKeyOrNull(String key) {
    for (final role in StaffRole.values) {
      if (role.path == key) return role;
    }
    return null;
  }
}
