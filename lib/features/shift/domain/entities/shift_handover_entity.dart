class ShiftHandoverEntity {
  const ShiftHandoverEntity({
    required this.fromLetter,
    required this.fromName,
    required this.shiftName,
    required this.handedOverAt,
    required this.note,
  });

  final String fromLetter;
  final String fromName;
  final String shiftName;
  final String handedOverAt;
  final String note;
}
