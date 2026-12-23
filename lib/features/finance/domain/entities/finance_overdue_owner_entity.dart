class FinanceOverdueOwnerEntity {
  const FinanceOverdueOwnerEntity(
      {required this.id,
      required this.letter,
      required this.title,
      required this.line,
      this.restrictionId}); //

  final String id;
  final String letter;
  final String title;
  final String line;
  final String? restrictionId; //
}
