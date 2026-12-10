class AdminGateShiftsEntity {
  const AdminGateShiftsEntity({
    required this.id,
    required this.gateName,
    required this.morning,
    required this.evening,
    this.night,
  });

  final String id;
  final String gateName;
  final String morning;
  final String evening;
  final String? night;
}
