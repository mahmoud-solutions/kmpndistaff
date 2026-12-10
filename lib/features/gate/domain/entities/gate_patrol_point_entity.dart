class GatePatrolPointEntity {
  const GatePatrolPointEntity({
    required this.number,
    required this.name,
    required this.checkFor,
    this.distanceMeters,
    this.nextPointName,
    required this.doneCount,
    required this.totalCount,
  });

  final int number;
  final String name;
  final String checkFor;

  /// Not known with a backend (`my_patrol` has no distance).
  final int? distanceMeters;

  /// The point after this one, when known.
  final String? nextPointName;
  final int doneCount;
  final int totalCount;
}
