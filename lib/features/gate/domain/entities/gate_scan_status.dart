enum GateScanStatus {
  allowed('allowed'),
  refused('refused'),
  worker('worker'),
  resident('resident'),
  lockdown('lockdown');

  const GateScanStatus(this.pathValue);

  final String pathValue;

  bool get isAllowed => this == allowed || this == worker || this == resident;

  static GateScanStatus fromPath(String? value) =>
      GateScanStatus.values.firstWhere((status) => status.pathValue == value,
          orElse: () => GateScanStatus.allowed);
}
