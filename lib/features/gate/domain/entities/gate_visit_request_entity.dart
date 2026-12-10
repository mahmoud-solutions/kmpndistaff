class GateVisitRequestEntity {
  const GateVisitRequestEntity({
    required this.visitorLetter,
    required this.visitorName,
    required this.visitorLine,
    required this.residentName,
    required this.residentPhone,
    required this.unit,
    required this.note,
  });

  final String visitorLetter;
  final String visitorName;
  final String visitorLine;
  final String residentName;
  final String residentPhone;
  final String unit;
  final String note;
}
