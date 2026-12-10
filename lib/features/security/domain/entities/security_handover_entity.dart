class SecurityHandoverEntity {
  const SecurityHandoverEntity({
    required this.letter,
    required this.fromName,
    required this.toName,
    required this.line,
    required this.time,
    this.isUnread = false,
  });

  final String letter;
  final String fromName;
  final String toName;
  final String line;
  final String time;
  final bool isUnread;
}
