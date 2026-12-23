class FinanceBillDetailEntity {
  const FinanceBillDetailEntity({
    required this.billId,
    required this.number,
    required this.billType,
    required this.status,
    required this.amountPiastres,
    required this.balancePiastres,
    required this.isOverdue,
    required this.lines,
    required this.events,
    this.unitName,
    this.titleAr,
    this.titleEn,
    this.periodStart,
    this.periodEnd,
    this.dueOn,
    this.payer,
    this.hasOpenDispute = false,
  });

  final String billId;
  final String number;
  final String billType;
  final String status;
  final int amountPiastres;
  final int balancePiastres;
  final bool isOverdue;
  final List<FinanceBillLineEntity> lines;
  final List<FinanceBillEventEntity> events;
  final String? unitName;
  final String? titleAr;
  final String? titleEn;
  final String? periodStart;
  final String? periodEnd;
  final String? dueOn;
  final String? payer;
  final bool hasOpenDispute;
}

class FinanceBillLineEntity {
  const FinanceBillLineEntity({
    required this.labelAr,
    required this.labelEn,
    required this.amountPiastres,
  });

  final String labelAr;
  final String labelEn;
  final int amountPiastres;
}

class FinanceBillEventEntity {
  const FinanceBillEventEntity({required this.kind, this.at});

  final String kind;
  final DateTime? at;
}
