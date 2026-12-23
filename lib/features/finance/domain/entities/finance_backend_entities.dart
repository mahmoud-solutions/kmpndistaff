import 'package:equatable/equatable.dart';

/// `finance_home`.
class FinanceHomeEntity extends Equatable {
  const FinanceHomeEntity({
    this.collectionPercent = 0,
    this.lateUnits = 0,
    this.pendingRefunds = 0,
    this.pendingDisputes = 0,
    this.pendingRegistrations = 0,
  });

  final int collectionPercent;
  final int lateUnits;
  final int pendingRefunds;
  final int pendingDisputes;
  final int pendingRegistrations;

  @override
  List<Object?> get props =>
      [collectionPercent, lateUnits, pendingRefunds, pendingDisputes];
}

/// The three finance lists of the staff app.
enum FinanceListKind { invoices, payments, refunds }

/// A row of `invoices_list`, `payments_list` or `refunds_list`.
class FinanceRowEntity extends Equatable {
  const FinanceRowEntity({
    required this.id,
    required this.title,
    required this.line,
    required this.amountPiastres,
    this.status,
    this.purpose,
    this.method,
    this.reason,
    this.happenedAt,
  });

  final String id;
  final String title;
  final String line;
  final String? purpose;
  final String? method;
  final String? reason;
  final DateTime? happenedAt;

  /// 100 piastres = 1 EGP.
  final int amountPiastres;
  final String? status;

  @override
  List<Object?> get props => [id, status, amountPiastres];
}

/// `refund_detail`: one refund with its booking and the payment.
class FinanceRefundDetailEntity extends Equatable {
  const FinanceRefundDetailEntity({
    required this.refundId,
    required this.status,
    required this.amountPiastres,
    this.reason,
    this.customerReason,
    this.rejectReason,
    this.facilityTitle,
    this.bookingStartsAt,
    this.cancelledAt,
    this.requestedByName,
    this.receiptNumber,
  });

  final String refundId;

  /// pending, approved, rejected, completed…
  final String status;
  final int amountPiastres;
  final String? reason;
  final String? customerReason;
  final String? rejectReason;
  final String? facilityTitle;
  final DateTime? bookingStartsAt;
  final DateTime? cancelledAt;
  final String? requestedByName;
  final String? receiptNumber;

  @override
  List<Object?> get props => [refundId, status, amountPiastres];
}

class FinanceDisputeRowEntity extends Equatable {
  const FinanceDisputeRowEntity({
    required this.disputeId,
    required this.status,
    required this.balancePiastres,
    this.billId,
    this.billNumber,
    this.unitId,
    this.unitName,
    this.submittedBy,
    this.submitterName,
    this.reason,
    this.decision,
    this.billStatus,
    this.handledBy,
    this.daysOpen = 0,
    this.createdAt,
    this.decidedAt,
  });

  final String disputeId;
  final String? billId;
  final String? billNumber;
  final int? unitId;
  final String? unitName;
  final int? submittedBy;
  final String? submitterName;
  final String? reason;
  final String status;
  final String? decision;
  final String? billStatus;
  final int balancePiastres;
  final int? handledBy;
  final int daysOpen;
  final DateTime? createdAt;
  final DateTime? decidedAt;

  @override
  List<Object?> get props => [disputeId, status, balancePiastres, decision];
}

class FinanceDisputeDetailEntity extends Equatable {
  const FinanceDisputeDetailEntity({
    required this.disputeId,
    required this.status,
    this.reason,
    this.details,
    this.attachmentPaths = const [],
    this.decision,
    this.newAmountPiastres,
    this.decisionNote,
    this.submitterName,
    this.handledByName,
    this.createdAt,
    this.decidedAt,
    this.reviewTargetDays,
    this.billId,
    this.billNumber,
    this.billType,
    this.billTitleAr,
    this.billTitleEn,
    this.unitId,
    this.unitName,
    this.dueOn,
    this.amountPiastres = 0,
    this.balancePiastres = 0,
  });

  final String disputeId;
  final String status;
  final String? reason;
  final String? details;
  final List<String> attachmentPaths;
  final String? decision;
  final int? newAmountPiastres;
  final String? decisionNote;
  final String? submitterName;
  final String? handledByName;
  final DateTime? createdAt;
  final DateTime? decidedAt;
  final int? reviewTargetDays;
  final String? billId;
  final String? billNumber;
  final String? billType;
  final String? billTitleAr;
  final String? billTitleEn;
  final int? unitId;
  final String? unitName;
  final String? dueOn;
  final int amountPiastres;
  final int balancePiastres;

  @override
  List<Object?> get props => [
        disputeId,
        status,
        decision,
        amountPiastres,
        balancePiastres,
      ];
}

class FinanceOverdueUnitRowEntity extends Equatable {
  const FinanceOverdueUnitRowEntity({
    required this.unitId,
    required this.overduePiastres,
    this.unitName,
    this.ownerName,
    this.oldestDueOn,
    this.daysOverdue = 0,
    this.overdueBills = 0,
    this.unitCount = 0,
    this.totalPiastres = 0,
    this.restrictionId, //
  });

  final int unitId;
  final String? restrictionId; //
  final String? unitName;
  final String? ownerName;
  final String? oldestDueOn;
  final int daysOverdue;
  final int overdueBills;
  final int overduePiastres;
  final int unitCount;
  final int totalPiastres;

  @override
  List<Object?> get props => //
      [unitId, overduePiastres, daysOverdue, restrictionId]; //
}

class FinanceReportMonthEntity extends Equatable {
  const FinanceReportMonthEntity({
    required this.month,
    required this.collectedPiastres,
  });

  final String month;
  final int collectedPiastres;

  @override
  List<Object?> get props => [month, collectedPiastres];
}

class FinanceReportEntity extends Equatable {
  const FinanceReportEntity({
    required this.range,
    this.months = const [],
    this.overduePiastres = 0,
    this.refundedPiastres = 0,
  });

  final String range;
  final List<FinanceReportMonthEntity> months;
  final int overduePiastres;
  final int refundedPiastres;

  @override
  List<Object?> get props => [range, months, overduePiastres, refundedPiastres];
}

class FinanceInvoicePreviewEntity extends Equatable {
  const FinanceInvoicePreviewEntity({
    required this.count,
    required this.totalPiastres,
    this.alreadyBilled = 0, //
    this.skipped = 0, //
  });

  final int count;
  final int totalPiastres;
  final int alreadyBilled; //
  final int skipped; //

  @override
  List<Object?> get props => [count, totalPiastres];
}

class FinanceRegistrationReviewEntity extends Equatable {
  const FinanceRegistrationReviewEntity({
    required this.id,
    required this.version,
    this.name,
    this.unitName,
    this.role,
    this.status,
    this.openDuesPiastres = 0,
    this.note,
  });

  final String id;
  final int version;
  final String? name;
  final String? unitName;
  final String? role;
  final String? status;
  final int openDuesPiastres;
  final String? note;

  @override
  List<Object?> get props => [id, version, openDuesPiastres, status];
}
