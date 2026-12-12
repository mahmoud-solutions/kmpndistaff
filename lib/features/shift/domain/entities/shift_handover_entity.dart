class ShiftHandoverEntity {
  const ShiftHandoverEntity({
    required this.fromLetter,
    required this.fromName,
    required this.shiftName,
    required this.handedOverAt,
    required this.note,
    this.audioPath,
    this.audioSeconds,
  });

  final String fromLetter;
  final String fromName;
  final String shiftName;
  final String handedOverAt;
  final String note;

  /// The voice note left by the person before, if any.
  final String? audioPath;
  final int? audioSeconds;
}
