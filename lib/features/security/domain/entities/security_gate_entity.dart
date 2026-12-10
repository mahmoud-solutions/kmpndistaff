class SecurityGateEntity {
  const SecurityGateEntity({
    required this.name,
    required this.officerName,
    required this.scannerState,
    required this.entriesLastHour,
  });

  final String name;
  final String officerName;
  final String scannerState;
  final int entriesLastHour;
}
