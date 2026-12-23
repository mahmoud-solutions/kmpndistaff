class AnnouncementTargetsEntity {
  const AnnouncementTargetsEntity({
    required this.allCount,
    required this.ownersCount,
    required this.tenantsCount,
    required this.zones,
    required this.buildings,
  });

  final int allCount;
  final int ownersCount;
  final int tenantsCount;
  final List<AnnouncementZoneTargetEntity> zones;
  final List<AnnouncementBuildingTargetEntity> buildings;
}

class AnnouncementZoneTargetEntity {
  const AnnouncementZoneTargetEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.buildingCount,
    required this.memberCount,
  });

  final int id;
  final String nameAr;
  final String nameEn;
  final int buildingCount;
  final int memberCount;
}

class AnnouncementBuildingTargetEntity {
  const AnnouncementBuildingTargetEntity({
    required this.id,
    required this.number,
    required this.zoneNameAr,
    required this.zoneNameEn,
    required this.memberCount,
    required this.units,
  });

  final int id;
  final String number;
  final String zoneNameAr;
  final String zoneNameEn;
  final int memberCount;
  final List<AnnouncementUnitTargetEntity> units;
}

class AnnouncementUnitTargetEntity {
  const AnnouncementUnitTargetEntity({
    required this.id,
    required this.name,
    required this.memberCount,
  });

  final int id;
  final String name;
  final int memberCount;
}
