import '../../../../core/result/result.dart';
import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/entities/finance_bill_detail_entity.dart'; //
import '../../domain/entities/finance_payment_detail_entity.dart'; //
import '../../domain/entities/finance_registration_row_entity.dart'; //
import '../../domain/entities/finance_unit_targets_entity.dart'; //
import '../../domain/repositories/finance_repository.dart';
import '../datasources/finance_remote_data_source.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  FinanceRepositoryImpl(this._remote);

  final FinanceRemoteDataSource _remote;

  @override
  ResultFuture<FinanceHomeEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<FinanceRowEntity>> getRows(
          {required int compoundId,
          required FinanceListKind kind,
          required String filter}) =>
      runAndCatchFailure(() =>
          _remote.getRows(compoundId: compoundId, kind: kind, filter: filter));

  @override
  ResultFuture<FinanceRefundDetailEntity> getRefund(String refundId) =>
      runAndCatchFailure(() => _remote.getRefund(refundId));

  @override
  ResultVoid acceptRefundException(String refundId) =>
      runAndCatchFailure(() => _remote.acceptRefundException(refundId));

  @override
  ResultVoid rejectRefundException(
          {required String refundId, required String reason}) =>
      runAndCatchFailure(() =>
          _remote.rejectRefundException(refundId: refundId, reason: reason));

  @override
  ResultFuture<List<FinanceDisputeRowEntity>> getDisputes(
          {required int compoundId, required String status}) =>
      runAndCatchFailure(
          () => _remote.getDisputes(compoundId: compoundId, status: status));

  @override
  ResultFuture<FinanceDisputeDetailEntity> getDisputeDetail(String disputeId) =>
      runAndCatchFailure(() => _remote.getDisputeDetail(disputeId));

  @override
  ResultVoid openDispute(String disputeId) =>
      runAndCatchFailure(() => _remote.openDispute(disputeId));

  @override
  ResultVoid decideDispute(
          {required String disputeId,
          required String decision,
          int? newAmountPiastres,
          required String note}) =>
      runAndCatchFailure(() => _remote.decideDispute(
          disputeId: disputeId,
          decision: decision,
          newAmountPiastres: newAmountPiastres,
          note: note));

  @override
  ResultFuture<List<FinanceOverdueUnitRowEntity>> getOverdueUnits(
          {required int compoundId, required String age}) =>
      runAndCatchFailure(
          () => _remote.getOverdueUnits(compoundId: compoundId, age: age));

  @override
  ResultFuture<FinanceReportEntity> getReports(
          {required int compoundId, required String range}) =>
      runAndCatchFailure(
          () => _remote.getReports(compoundId: compoundId, range: range));

  @override
  ResultFuture<FinanceInvoicePreviewEntity> previewInvoiceRun(
          {required int compoundId,
          required String billType,
          required String period,
          required String periodStart,
          required String dueOn,
          List<int>? unitIds}) =>
      runAndCatchFailure(() => _remote.previewInvoiceRun(
          compoundId: compoundId,
          billType: billType,
          period: period,
          periodStart: periodStart,
          dueOn: dueOn,
          unitIds: unitIds));

  @override
  ResultVoid issueInvoiceRun(
          {required int compoundId,
          required String billType,
          required String period,
          required String periodStart,
          required String dueOn,
          List<int>? unitIds,
          required int expectedCount,
          required int expectedTotalPiastres}) =>
      runAndCatchFailure(() => _remote.issueInvoiceRun(
          compoundId: compoundId,
          billType: billType,
          period: period,
          periodStart: periodStart,
          dueOn: dueOn,
          unitIds: unitIds,
          expectedCount: expectedCount,
          expectedTotalPiastres: expectedTotalPiastres));

  @override
  ResultFuture<FinanceRegistrationReviewEntity> getRegistrationReview(
          String registrationId) =>
      runAndCatchFailure(() => _remote.getRegistrationReview(registrationId));

  @override
  ResultVoid confirmRegistrationFinance(
          {required String registrationId,
          required String note,
          required int expectedVersion}) =>
      runAndCatchFailure(() => _remote.confirmRegistrationFinance(
          registrationId: registrationId,
          note: note,
          expectedVersion: expectedVersion));

  @override
  ResultVoid holdRegistrationFinance(
          {required String registrationId,
          required String note,
          required int expectedVersion}) =>
      runAndCatchFailure(() => _remote.holdRegistrationFinance(
          registrationId: registrationId,
          note: note,
          expectedVersion: expectedVersion));

  @override //
  ResultFuture<FinanceBillDetailEntity> getBillDetail(String billId) => //
      runAndCatchFailure(() => _remote.getBillDetail(billId)); //

  @override //
  ResultVoid postBillReminder(String billId) => //
      runAndCatchFailure(() => _remote.postBillReminder(billId)); //

  @override //
  ResultFuture<FinancePaymentDetailEntity> getPaymentDetail( //
          String paymentId) => //
      runAndCatchFailure(() => _remote.getPaymentDetail(paymentId)); //

  @override //
  ResultFuture<List<FinanceRegistrationRowEntity>> getRegistrations( //
          int compoundId) => //
      runAndCatchFailure(() => _remote.getRegistrations(compoundId)); //

  @override //
  ResultFuture<List<FinanceBuildingTargetEntity>> getUnitTargets( //
          int compoundId) => //
      runAndCatchFailure(() => _remote.getUnitTargets(compoundId)); //
}
