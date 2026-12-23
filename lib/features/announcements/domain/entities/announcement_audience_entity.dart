class AnnouncementAudienceEntity {
  const AnnouncementAudienceEntity({
    required this.kind,
    required this.label,
    required this.memberCount,
    this.targetId,
    this.unitIds = const [],
  });

  final String kind;
  final String label;
  final int memberCount;
  final int? targetId;
  final List<int> unitIds;
}
