enum TechTaskStage {
  assigned('assigned'),
  onTheWay('on-the-way');

  const TechTaskStage(this.queryValue);

  final String queryValue;

  static TechTaskStage fromQuery(String? value) =>
      TechTaskStage.values.firstWhere((stage) => stage.queryValue == value,
          orElse: () => TechTaskStage.assigned);
}
