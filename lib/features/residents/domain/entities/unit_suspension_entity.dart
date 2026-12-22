class UnitSuspensionEntity {
  const UnitSuspensionEntity({
    required this.id,
    required this.kind,
    this.startsOn,
    this.endsOn,
  });

  final String id;
  final String kind;
  final DateTime? startsOn;
  final DateTime? endsOn;
}
