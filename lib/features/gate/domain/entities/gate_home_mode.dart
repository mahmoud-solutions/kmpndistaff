enum GateHomeMode {
  normal('normal'),
  onBreak('break'),
  offline('offline');

  const GateHomeMode(this.queryValue);

  final String queryValue;

  static GateHomeMode fromQuery(String? value) =>
      GateHomeMode.values.firstWhere((mode) => mode.queryValue == value,
          orElse: () => GateHomeMode.normal);
}
