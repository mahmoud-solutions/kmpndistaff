import '../../../../core/result/result.dart';
import '../entities/finance_backend_entities.dart';
import '../entities/finance_bill_detail_entity.dart'; //
import '../entities/finance_payment_detail_entity.dart'; //
import '../entities/finance_registration_row_entity.dart'; //
import '../entities/finance_unit_targets_entity.dart'; //

abstract interface class FinanceRepository {
  /// finance_home figures.
  ResultFuture<FinanceHomeEntity> getHome(int compoundId);

  /// invoices_list, payments_list or refunds_list with their filter.
  ResultFuture<List<FinanceRowEntity>> getRows(
      {required int compoundId,
      required FinanceListKind kind,
      required String filter});

  /// refund_detail.
  ResultFuture<FinanceRefundDetailEntity> getRefund(String refundId);

  /// accept_refund_exception.
  ResultVoid acceptRefundException(String refundId);

  /// reject_refund_exception.
  ResultVoid rejectRefundException(
      {required String refundId, required String reason});

  /// disputes_list.
  ResultFuture<List<FinanceDisputeRowEntity>> getDisputes(
      {required int compoundId, required String status});

  /// dispute_detail.
  ResultFuture<FinanceDisputeDetailEntity> getDisputeDetail(String disputeId);

  /// open_dispute.
  ResultVoid openDispute(String disputeId);

  /// decide_dispute.
  ResultVoid decideDispute(
      {required String disputeId,
      required String decision,
      int? newAmountPiastres,
      required String note});

  /// overdue_units.
  ResultFuture<List<FinanceOverdueUnitRowEntity>> getOverdueUnits(
      {required int compoundId, required String age});

  /// finance_reports.
  ResultFuture<FinanceReportEntity> getReports(
      {required int compoundId, required String range});

  /// preview_invoice_run.
  ResultFuture<FinanceInvoicePreviewEntity> previewInvoiceRun(
      {required int compoundId,
      required String billType,
      required String period,
      required String periodStart,
      required String dueOn,
      List<int>? unitIds});

  /// issue_invoice_run.
  ResultVoid issueInvoiceRun(
      {required int compoundId,
      required String billType,
      required String period,
      required String periodStart,
      required String dueOn,
      List<int>? unitIds,
      required int expectedCount,
      required int expectedTotalPiastres});

  /// registration_review_data.
  ResultFuture<FinanceRegistrationReviewEntity> getRegistrationReview(
      String registrationId);

  /// confirm_registration_finance.
  ResultVoid confirmRegistrationFinance(
      {required String registrationId,
      required String note,
      required int expectedVersion});

  /// hold_registration_finance.
  ResultVoid holdRegistrationFinance(
      {required String registrationId,
      required String note,
      required int expectedVersion});

  ResultFuture<FinanceBillDetailEntity> getBillDetail(String billId); //

  ResultVoid postBillReminder(String billId); //

  ResultFuture<FinancePaymentDetailEntity> getPaymentDetail(String paymentId); //

  ResultFuture<List<FinanceRegistrationRowEntity>> getRegistrations( //
      int compoundId); //

  ResultFuture<List<FinanceBuildingTargetEntity>> getUnitTargets( //
      int compoundId); //
}
