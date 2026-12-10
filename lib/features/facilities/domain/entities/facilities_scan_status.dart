enum FacilitiesScanStatus {
  valid,
  wrongTime;

  static FacilitiesScanStatus fromName(String? name) =>
      values.firstWhere((status) => status.name == name,
          orElse: () => FacilitiesScanStatus.valid);
}
