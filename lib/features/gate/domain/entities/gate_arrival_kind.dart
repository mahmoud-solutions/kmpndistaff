enum GateArrivalKind {
  rideOnTime('ride'),
  rideOutsideWindow('ride-late'),
  truck('truck'),
  delivery('delivery');

  const GateArrivalKind(this.pathValue);

  final String pathValue;

  bool get isAllowed => this != rideOutsideWindow;

  static GateArrivalKind fromPath(String? value) =>
      GateArrivalKind.values.firstWhere((kind) => kind.pathValue == value,
          orElse: () => GateArrivalKind.rideOnTime);
}
