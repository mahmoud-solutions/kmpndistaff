class DeskParcelEntity {
  const DeskParcelEntity({
    required this.id,
    required this.residentName,
    required this.carrier,
    required this.unit,
    required this.receivedAgo,
  });

  final String id;
  final String residentName;
  final String carrier;
  final String unit;
  final String receivedAgo;
}
