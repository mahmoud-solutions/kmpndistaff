class AdminAttendanceEntity {
  const AdminAttendanceEntity({
    required this.id,
    required this.letter,
    required this.name,
    required this.line,
    required this.isLate,
  });

  final String id;
  final String letter;
  final String name;
  final String line;
  final bool isLate;
}
