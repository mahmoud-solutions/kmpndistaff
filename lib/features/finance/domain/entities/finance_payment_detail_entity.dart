class FinancePaymentDetailEntity {
  const FinancePaymentDetailEntity({
    required this.paymentId,
    required this.status,
    required this.amountPiastres,
    required this.feePiastres,
    required this.totalPiastres,
    required this.bills,
    this.purpose,
    this.method,
    this.receiptNumber,
    this.payerName,
    this.unitName,
    this.failureCode,
    this.createdAt,
    this.succeededAt,
  });

  final String paymentId;
  final String status;
  final int amountPiastres;
  final int feePiastres;
  final int totalPiastres;
  final List<FinancePaidBillEntity> bills;
  final String? purpose;
  final String? method;
  final String? receiptNumber;
  final String? payerName;
  final String? unitName;
  final String? failureCode;
  final DateTime? createdAt;
  final DateTime? succeededAt;
}

class FinancePaidBillEntity {
  const FinancePaidBillEntity({
    required this.billId,
    required this.number,
    required this.amountPiastres,
    this.titleAr,
    this.titleEn,
  });

  final String billId;
  final String number;
  final int amountPiastres;
  final String? titleAr;
  final String? titleEn;
}
