/// The staff account's state in one compound (`my_staff_compounds.status`).
enum StaffMembershipStatus {
  /// Added by the admin, not yet activated by the staff member.
  invited,
  active,
  suspended,
  removed;

  static StaffMembershipStatus fromCode(String? code) =>
      StaffMembershipStatus.values.firstWhere(
        (status) => status.name == code,
        orElse: () => StaffMembershipStatus.removed,
      );

  bool get canUseTheApp => this == invited || this == active;
}
