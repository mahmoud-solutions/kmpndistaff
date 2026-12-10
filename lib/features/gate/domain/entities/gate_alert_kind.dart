enum GateAlertKind {
  ambulance('ambulance'),
  lockdown('lockdown');

  const GateAlertKind(this.pathValue);

  final String pathValue;

  static GateAlertKind fromPath(String? value) =>
      GateAlertKind.values.firstWhere((kind) => kind.pathValue == value,
          orElse: () => GateAlertKind.ambulance);
}
