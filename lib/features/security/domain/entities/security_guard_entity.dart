class SecurityGuardEntity {
  const SecurityGuardEntity({
    required this.id,
    required this.letter,
    required this.name,
    required this.line,
    required this.time,
    this.isLate = false,
  });

  final String id;
  final String letter;
  final String name;
  final String line;
  final String time;
  final bool isLate;
}
