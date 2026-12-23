import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/entities/finance_bill_detail_entity.dart'; //
import '../../domain/entities/finance_payment_detail_entity.dart'; //
import '../../domain/entities/finance_registration_row_entity.dart'; //
import '../../domain/entities/finance_unit_targets_entity.dart'; //

/// Calls of the Finance feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class FinanceRemoteDataSource {
  Future<FinanceHomeEntity> getHome(int compoundId);

  Future<List<FinanceRowEntity>> getRows(
      {required int compoundId,
      required FinanceListKind kind,
      required String filter});

  Future<FinanceRefundDetailEntity> getRefund(String refundId);

  Future<void> acceptRefundException(String refundId);

  Future<void> rejectRefundException(
      {required String refundId, required String reason});

  Future<List<FinanceDisputeRowEntity>> getDisputes(
      {required int compoundId, required String status});

  Future<FinanceDisputeDetailEntity> getDisputeDetail(String disputeId);

  Future<void> openDispute(String disputeId);

  Future<void> decideDispute(
      {required String disputeId,
      required String decision,
      int? newAmountPiastres,
      required String note});

  Future<List<FinanceOverdueUnitRowEntity>> getOverdueUnits(
      {required int compoundId, required String age});

  Future<FinanceReportEntity> getReports(
      {required int compoundId, required String range});

  Future<FinanceInvoicePreviewEntity> previewInvoiceRun(
      {required int compoundId,
      required String billType,
      required String period,
      required String periodStart,
      required String dueOn,
      List<int>? unitIds});

  Future<void> issueInvoiceRun(
      {required int compoundId,
      required String billType,
      required String period,
      required String periodStart,
      required String dueOn,
      List<int>? unitIds,
      required int expectedCount,
      required int expectedTotalPiastres});

  Future<FinanceRegistrationReviewEntity> getRegistrationReview(
      String registrationId);

  Future<void> confirmRegistrationFinance(
      {required String registrationId,
      required String note,
      required int expectedVersion});

  Future<void> holdRegistrationFinance(
      {required String registrationId,
      required String note,
      required int expectedVersion});

  Future<FinanceBillDetailEntity> getBillDetail(String billId); //

  Future<void> postBillReminder(String billId); //

  Future<FinancePaymentDetailEntity> getPaymentDetail(String paymentId); //

  Future<List<FinanceRegistrationRowEntity>> getRegistrations(int compoundId); //

  Future<List<FinanceBuildingTargetEntity>> getUnitTargets(int compoundId); //
}
