class AnnouncementDetailEntity {
  const AnnouncementDetailEntity({
    required this.id,
    required this.typeCode,
    required this.status,
    required this.subjectAr,
    required this.subjectEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.audienceKind,
    required this.recipientCount,
    required this.readCount,
    required this.readers,
    this.coverPath,
    this.createdAt,
    this.sendAt,
    this.publishedAt,
    this.zoneNameAr,
    this.zoneNameEn,
    this.buildingNumber,
    this.unitNames = const [],
  });

  final int id;
  final String typeCode;
  final String status;
  final String subjectAr;
  final String subjectEn;
  final String bodyAr;
  final String bodyEn;
  final String audienceKind;
  final int recipientCount;
  final int readCount;
  final List<AnnouncementReaderEntity> readers;
  final String? coverPath;
  final DateTime? createdAt;
  final DateTime? sendAt;
  final DateTime? publishedAt;
  final String? zoneNameAr;
  final String? zoneNameEn;
  final String? buildingNumber;
  final List<String> unitNames;
}

class AnnouncementReaderEntity {
  const AnnouncementReaderEntity({
    required this.nameAr,
    required this.nameEn,
    this.readAt,
  });

  final String nameAr;
  final String nameEn;
  final DateTime? readAt;
}
