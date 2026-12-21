class DeskLostReportEntity {
  const DeskLostReportEntity({
    required this.id,
    required this.what,
    required this.isLikelyMatch,
    this.description,
    this.lostOn,
    this.lostAround,
    this.reporterProfileId,
    this.reporterName,
    this.reporterPhone,
    this.unitName,
  });

  final String id;
  final String what;
  final bool isLikelyMatch;
  final String? description;
  final DateTime? lostOn;
  final String? lostAround;
  final int? reporterProfileId;
  final String? reporterName;
  final String? reporterPhone;
  final String? unitName;
}
