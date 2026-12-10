enum GateResidentAnswer {
  approved('approved'),
  refused('refused'),
  noAnswer('no-answer');

  const GateResidentAnswer(this.pathValue);

  final String pathValue;

  static GateResidentAnswer fromPath(String? value) => GateResidentAnswer.values
      .firstWhere((answer) => answer.pathValue == value,
          orElse: () => GateResidentAnswer.noAnswer);
}
