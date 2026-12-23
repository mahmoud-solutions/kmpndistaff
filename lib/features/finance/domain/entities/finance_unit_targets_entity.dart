class FinanceBuildingTargetEntity {
  const FinanceBuildingTargetEntity({
    required this.id,
    required this.number,
    required this.zoneNameAr,
    required this.zoneNameEn,
    required this.units,
  });

  final int id;
  final String number;
  final String zoneNameAr;
  final String zoneNameEn;
  final List<FinanceUnitTargetEntity> units;
}

class FinanceUnitTargetEntity {
  const FinanceUnitTargetEntity({
    required this.id,
    required this.name,
    required this.unitType,
    this.ownerName,
  });

  final int id;
  final String name;
  final String unitType;
  final String? ownerName;
}
