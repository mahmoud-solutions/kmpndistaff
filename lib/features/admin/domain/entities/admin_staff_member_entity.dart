class AdminStaffMemberEntity {
  const AdminStaffMemberEntity({
    required this.id,
    required this.letter,
    required this.name,
    required this.role,
    required this.isOnShift,
  });

  final String id;
  final String letter;
  final String name;
  final String role;
  final bool isOnShift;
}
