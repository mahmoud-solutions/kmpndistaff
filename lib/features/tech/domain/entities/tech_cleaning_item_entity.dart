class TechCleaningItemEntity {
  const TechCleaningItemEntity(
      {required this.number,
      required this.title,
      required this.line,
      this.isPostponed = false,
      this.isDone = false,
      this.index});

  final int number;
  final String title;
  final String line;
  final bool isPostponed;
  final bool isDone;
  final int? index;
}
