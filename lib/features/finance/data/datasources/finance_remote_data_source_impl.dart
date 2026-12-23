import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/entities/finance_bill_detail_entity.dart'; //
import '../../domain/entities/finance_payment_detail_entity.dart'; //
import '../../domain/entities/finance_registration_row_entity.dart'; //
import '../../domain/entities/finance_unit_targets_entity.dart'; //
import 'finance_remote_data_source.dart';

/// Sections W5-01 to W5-03 of the API guide (finance staff).
class FinanceRemoteDataSourceImpl implements FinanceRemoteDataSource {
  FinanceRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<FinanceHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'finance_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final needs =
        json.readMapOrNull('needs_decision') ?? const <String, dynamic>{};
    return FinanceHomeEntity(
      collectionPercent:
          json.findFirstInt(const ['collection_percent_this_month']) ?? 0,
      lateUnits: json.readIntOrNull('late_units') ?? 0,
      pendingRefunds: needs.readIntOrNull('refunds') ?? 0,
      pendingDisputes: needs.readIntOrNull('disputes') ?? 0,
      pendingRegistrations: needs.readIntOrNull('registrations') ?? 0,
    );
  }

  @override
  Future<List<FinanceRowEntity>> getRows({
    required int compoundId,
    required FinanceListKind kind,
    required String filter,
  }) async {
    final (function, filterParam) = switch (kind) {
      FinanceListKind.invoices => ('invoices_list', 'p_filter'),
      FinanceListKind.payments => ('payments_list', 'p_range'),
      FinanceListKind.refunds => ('refunds_list', 'p_filter'),
    };
    final rows = await _rpc.callRpcFunctionReturningList(function, {
      'p_compound_id': compoundId,
      filterParam: filter,
    });
    return [
      for (final row in rows)
        switch (kind) {
          FinanceListKind.invoices => FinanceRowEntity(
              id: row.readStringOrDefault('bill_id'),
              title: [
                row.readStringOrNull('unit_name'),
                row.readStringOrNull('owner_name')
              ].whereType<String>().join('، '),
              line: [
                row.readStringOrNull('number'),
                row.readStringOrNull('due_on')
              ].whereType<String>().join('، '),
              amountPiastres: row.readIntOrNull('balance_piastres') ??
                  row.readIntOrNull('amount_piastres') ??
                  0,
              status: row.readStringOrNull('status'),
            ),
          FinanceListKind.payments => FinanceRowEntity(
              id: row.readStringOrDefault('payment_id'),
              title: [
                row.readStringOrNull('payer_name'),
                row.readStringOrNull('unit_name')
              ].whereType<String>().join('، '),
              line: row.readStringOrNull('receipt_number') ?? '',
              amountPiastres: row.readIntOrNull('total_piastres') ??
                  row.readIntOrNull('amount_piastres') ??
                  0,
              status: row.readStringOrNull('status'),
              purpose: row.readStringOrNull('purpose'),
              method: row.readStringOrNull('method'),
              happenedAt: row.readLocalDateTimeOrNull('created_at'),
            ),
          FinanceListKind.refunds => FinanceRowEntity(
              id: row.readStringOrDefault('refund_id'),
              title: [
                row.readStringOrNull('payer_name'),
                row.readStringOrNull('unit_name')
              ].whereType<String>().join('، '),
              line: row.readStringOrNull('request_reason') ??
                  row.readStringOrNull('reject_reason') ??
                  '',
              amountPiastres: row.readIntOrNull('amount_piastres') ?? 0,
              status: row.readStringOrNull('status'),
              reason: row.readStringOrNull('reason'),
              happenedAt: row.readLocalDateTimeOrNull('created_at'),
            ),
        },
    ];
  }

  /// refund_detail: {refund_id, status, mode, reason, amount_piastres,
  /// created_at, customer_reason, reject_reason, cancelled_at, booking
  /// {starts_at, facility {title_a, title_e}}, payment {receipt_number},
  /// requested_by {name}}.
  @override
  Future<FinanceRefundDetailEntity> getRefund(String refundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'refund_detail',
          {'p_refund_id': refundId},
        ) ??
        const <String, dynamic>{};
    final booking = json.readMapOrNull('booking');
    final facility = booking?.readMapOrNull('facility');
    return FinanceRefundDetailEntity(
      refundId: json.readStringOrNull('refund_id') ?? refundId,
      status: json.readStringOrDefault('status'),
      amountPiastres: json.readIntOrNull('amount_piastres') ?? 0,
      reason: json.readStringOrNull('reason'),
      customerReason: json.readStringOrNull('customer_reason'),
      rejectReason: json.readStringOrNull('reject_reason'),
      facilityTitle: facility?.readStringOrNull('title_a') ??
          facility?.readStringOrNull('title_e'),
      bookingStartsAt: booking?.readLocalDateTimeOrNull('starts_at'),
      cancelledAt: json.readLocalDateTimeOrNull('cancelled_at'),
      requestedByName:
          json.readMapOrNull('requested_by')?.readStringOrNull('name'),
      receiptNumber:
          json.readMapOrNull('payment')?.readStringOrNull('receipt_number'),
    );
  }

  @override
  Future<void> acceptRefundException(String refundId) => _rpc.callRpcFunction(
        'accept_refund_exception',
        {'p_refund_id': refundId},
      );

  @override
  Future<void> rejectRefundException({
    required String refundId,
    required String reason,
  }) =>
      _rpc.callRpcFunction('reject_refund_exception', {
        'p_refund_id': refundId,
        'p_reason': reason.trim(),
      });

  @override
  Future<List<FinanceDisputeRowEntity>> getDisputes({
    required int compoundId,
    required String status,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('disputes_list', {
      'p_compound_id': compoundId,
      'p_status': status,
    });
    return [
      for (final row in rows)
        FinanceDisputeRowEntity(
          disputeId: row.readStringOrDefault('dispute_id'),
          billId: row.readStringOrNull('bill_id'),
          billNumber: row.readStringOrNull('bill_number'),
          unitId: row.readIntOrNull('unit_id'),
          unitName: row.readStringOrNull('unit_name'),
          submittedBy: row.readIntOrNull('submitted_by'),
          submitterName: row.readStringOrNull('submitter_name'),
          reason: row.readStringOrNull('reason'),
          status: row.readStringOrDefault('status'),
          decision: row.readStringOrNull('decision'),
          billStatus: row.readStringOrNull('bill_status'),
          balancePiastres: row.readIntOrNull('balance_piastres') ?? 0,
          handledBy: row.readIntOrNull('handled_by'),
          daysOpen: row.readIntOrNull('days_open') ?? 0,
          createdAt: row.readLocalDateTimeOrNull('created_at'),
          decidedAt: row.readLocalDateTimeOrNull('decided_at'),
        ),
    ];
  }

  @override
  Future<FinanceDisputeDetailEntity> getDisputeDetail(String disputeId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'dispute_detail',
          {'p_dispute_id': disputeId},
        ) ??
        const <String, dynamic>{};
    final bill = json.readMapOrNull('bill');
    return FinanceDisputeDetailEntity(
      disputeId: json.readStringOrNull('dispute_id') ?? disputeId,
      status: json.readStringOrDefault('status'),
      reason: json.readStringOrNull('reason'),
      details: json.readStringOrNull('details'),
      attachmentPaths: json.readListOfStrings('attachment_paths'),
      decision: json.readStringOrNull('decision'),
      newAmountPiastres: json.readIntOrNull('new_amount_piastres'),
      decisionNote: json.readStringOrNull('decision_note'),
      submitterName: json.readStringOrNull('submitter_name'),
      handledByName: json.readStringOrNull('handled_by_name'),
      createdAt: json.readLocalDateTimeOrNull('created_at'),
      decidedAt: json.readLocalDateTimeOrNull('decided_at'),
      reviewTargetDays: json.readIntOrNull('review_target_days'),
      billId: bill?.readStringOrNull('bill_id'),
      billNumber: bill?.readStringOrNull('number'),
      billType: bill?.readStringOrNull('bill_type'),
      billTitleAr: bill?.readStringOrNull('title_a'),
      billTitleEn: bill?.readStringOrNull('title_e'),
      unitId: bill?.readIntOrNull('unit_id'),
      unitName: bill?.readStringOrNull('unit_name'),
      dueOn: bill?.readStringOrNull('due_on'),
      amountPiastres: bill?.readIntOrNull('amount_piastres') ?? 0,
      balancePiastres: bill?.readIntOrNull('balance_piastres') ?? 0,
    );
  }

  @override
  Future<void> openDispute(String disputeId) => _rpc.callRpcFunction(
        'open_dispute',
        {'p_dispute_id': disputeId},
      );

  @override
  Future<void> decideDispute({
    required String disputeId,
    required String decision,
    int? newAmountPiastres,
    required String note,
  }) =>
      _rpc.callRpcFunction('decide_dispute', {
        'p_dispute_id': disputeId,
        'p_decision': decision,
        'p_new_amount_piastres': newAmountPiastres,
        'p_note': note.trim(),
      });

  @override
  Future<List<FinanceOverdueUnitRowEntity>> getOverdueUnits({
    required int compoundId,
    required String age,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('overdue_units', {
      'p_compound_id': compoundId,
      'p_age': age,
    });
    return [
      for (final row in rows)
        FinanceOverdueUnitRowEntity(
          unitId: row.readIntOrNull('unit_id') ?? 0,
          unitName: row.readStringOrNull('unit_name'),
          ownerName: row.readStringOrNull('owner_name'),
          oldestDueOn: row.readStringOrNull('oldest_due_on'),
          daysOverdue: row.readIntOrNull('days_overdue') ?? 0,
          overdueBills: row.readIntOrNull('overdue_bills') ?? 0,
          overduePiastres: row.readIntOrNull('overdue_piastres') ?? 0,
          unitCount: row.readIntOrNull('unit_count') ?? 0,
          totalPiastres: row.readIntOrNull('total_piastres') ?? 0,
          restrictionId: row.readStringOrNull('restriction_id'), //
        ),
    ];
  }

  @override
  Future<FinanceReportEntity> getReports({
    required int compoundId,
    required String range,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'finance_reports',
          {'p_compound_id': compoundId, 'p_range': range},
        ) ??
        const <String, dynamic>{};
    return FinanceReportEntity(
      range: json.readStringOrNull('range') ?? range,
      months: [
        for (final m in json.readListOfMaps('months'))
          FinanceReportMonthEntity(
            month: m.readStringOrDefault('month'),
            collectedPiastres: m.readIntOrNull('collected_piastres') ?? 0,
          ),
      ],
      overduePiastres: json.readIntOrNull('overdue_piastres') ?? 0,
      refundedPiastres: json.readIntOrNull('refunded_piastres') ?? 0,
    );
  }

  @override
  Future<FinanceInvoicePreviewEntity> previewInvoiceRun({
    required int compoundId,
    required String billType,
    required String period,
    required String periodStart,
    required String dueOn,
    List<int>? unitIds,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'preview_invoice_run',
          {
            'p_compound_id': compoundId,
            'p_bill_type': billType,
            'p_period': period,
            'p_period_start': periodStart,
            'p_due_on': dueOn,
            'p_unit_ids': unitIds,
          },
        ) ??
        const <String, dynamic>{};
    return FinanceInvoicePreviewEntity(
      count: json.readIntOrNull('count') ??
          json.readIntOrNull('invoice_count') ??
          json.readIntOrNull('unit_count') ??
          0,
      totalPiastres: json.readIntOrNull('total_piastres') ??
          json.readIntOrNull('total_amount_piastres') ??
          0,
      alreadyBilled: json.readIntOrNull('already_billed') ?? 0, //
      skipped: json.readListOfMaps('skipped').length, //
    );
  }

  @override
  Future<void> issueInvoiceRun({
    required int compoundId,
    required String billType,
    required String period,
    required String periodStart,
    required String dueOn,
    List<int>? unitIds,
    required int expectedCount,
    required int expectedTotalPiastres,
  }) =>
      _rpc.callRpcFunction('issue_invoice_run', {
        'p_id': const Uuid().v7(),
        'p_compound_id': compoundId,
        'p_bill_type': billType,
        'p_period': period,
        'p_period_start': periodStart,
        'p_due_on': dueOn,
        'p_unit_ids': unitIds,
        'p_expected_count': expectedCount,
        'p_expected_total_piastres': expectedTotalPiastres,
      });

  @override
  Future<FinanceRegistrationReviewEntity> getRegistrationReview(
    String registrationId,
  ) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'registration_review_data',
          {'p_id': registrationId},
        ) ??
        const <String, dynamic>{};
    return FinanceRegistrationReviewEntity(
      id: json.readStringOrNull('id') ?? registrationId,
      version: json.readIntOrNull('version') ?? 0,
      name: json.readStringOrNull('name_ar') ??
          json.readStringOrNull('name_en') ??
          json.readStringOrNull('name'),
      unitName: json.readStringOrNull('unit_name'),
      role: json.readStringOrNull('role'),
      status: json.readStringOrNull('status'),
      openDuesPiastres: json.readIntOrNull('open_dues_piastres') ?? 0,
      note: json.readStringOrNull('note'),
    );
  }

  @override
  Future<void> confirmRegistrationFinance({
    required String registrationId,
    required String note,
    required int expectedVersion,
  }) =>
      _rpc.callRpcFunction('confirm_registration_finance', {
        'p_id': registrationId,
        'p_note': note.trim(),
        'p_expected_version': expectedVersion,
      });

  @override
  Future<void> holdRegistrationFinance({
    required String registrationId,
    required String note,
    required int expectedVersion,
  }) =>
      _rpc.callRpcFunction('hold_registration_finance', {
        'p_id': registrationId,
        'p_note': note.trim(),
        'p_expected_version': expectedVersion,
      });

  @override //
  Future<FinanceBillDetailEntity> getBillDetail(String billId) async { //
    final json = await _rpc.callRpcFunctionReturningObject( //
          'bill_detail', //
          {'p_bill_id': billId}, //
        ) ?? //
        const <String, dynamic>{}; //
    return FinanceBillDetailEntity( //
      billId: json.readStringOrNull('bill_id') ?? billId, //
      number: json.readStringOrDefault('number'), //
      billType: json.readStringOrDefault('bill_type', 'other'), //
      status: json.readStringOrDefault('status', 'open'), //
      amountPiastres: json.readIntOrNull('amount_piastres') ?? 0, //
      balancePiastres: json.readIntOrNull('balance_piastres') ?? 0, //
      isOverdue: json.readBoolOrDefault('is_overdue'), //
      hasOpenDispute: json.readBoolOrDefault('has_open_dispute'), //
      unitName: json.readStringOrNull('unit_name'), //
      titleAr: json.readStringOrNull('title_a'), //
      titleEn: json.readStringOrNull('title_e'), //
      periodStart: json.readStringOrNull('period_start'), //
      periodEnd: json.readStringOrNull('period_end'), //
      dueOn: json.readStringOrNull('due_on'), //
      payer: json.readStringOrNull('payer'), //
      lines: [ //
        for (final line in json.readListOfMaps('lines')) //
          FinanceBillLineEntity( //
            labelAr: line.readStringOrDefault('label_a'), //
            labelEn: line.readStringOrDefault('label_e'), //
            amountPiastres: line.readIntOrNull('amount_piastres') ?? 0, //
          ), //
      ], //
      events: [ //
        for (final event in json.readListOfMaps('timeline')) //
          FinanceBillEventEntity( //
            kind: event.readStringOrDefault('kind'), //
            at: event.readLocalDateTimeOrNull('at'), //
          ), //
      ], //
    ); //
  } //

  @override //
  Future<void> postBillReminder(String billId) => //
      _rpc.callRpcFunction('send_bill_reminder', {'p_bill_id': billId}); //

  @override //
  Future<FinancePaymentDetailEntity> getPaymentDetail(String paymentId) async { //
    final json = await _rpc.callRpcFunctionReturningObject( //
          'payment_detail', //
          {'p_payment_id': paymentId}, //
        ) ?? //
        const <String, dynamic>{}; //
    return FinancePaymentDetailEntity( //
      paymentId: json.readStringOrNull('payment_id') ?? paymentId, //
      status: json.readStringOrDefault('status'), //
      amountPiastres: json.readIntOrNull('amount_piastres') ?? 0, //
      feePiastres: json.readIntOrNull('fee_piastres') ?? 0, //
      totalPiastres: json.readIntOrNull('total_piastres') ?? 0, //
      purpose: json.readStringOrNull('purpose'), //
      method: json.readStringOrNull('method'), //
      receiptNumber: json.readStringOrNull('receipt_number'), //
      payerName: json.readStringOrNull('payer_name'), //
      unitName: json.readStringOrNull('unit_name'), //
      failureCode: json.readStringOrNull('failure_code'), //
      createdAt: json.readLocalDateTimeOrNull('created_at'), //
      succeededAt: json.readLocalDateTimeOrNull('succeeded_at'), //
      bills: [ //
        for (final bill in json.readListOfMaps('bills')) //
          FinancePaidBillEntity( //
            billId: bill.readStringOrDefault('bill_id'), //
            number: bill.readStringOrDefault('number'), //
            amountPiastres: bill.readIntOrNull('amount_piastres') ?? 0, //
            titleAr: bill.readStringOrNull('title_a'), //
            titleEn: bill.readStringOrNull('title_e'), //
          ), //
      ], //
    ); //
  } //

  @override //
  Future<List<FinanceRegistrationRowEntity>> getRegistrations( //
      int compoundId) async { //
    final rows = await _rpc.callRpcFunctionReturningList( //
      'finance_registrations_list', //
      {'p_compound_id': compoundId}, //
    ); //
    return [ //
      for (final row in rows) //
        FinanceRegistrationRowEntity( //
          registrationId: row.readStringOrDefault('registration_id'), //
          relationship: row.readStringOrDefault('relationship'), //
          openDuesPiastres: row.readIntOrNull('open_dues_piastres') ?? 0, //
          profileName: row.readStringOrNull('profile_name'), //
          unitName: row.readStringOrNull('unit_name'), //
          submittedAt: row.readLocalDateTimeOrNull('submitted_at'), //
        ), //
    ]; //
  } //

  @override //
  Future<List<FinanceBuildingTargetEntity>> getUnitTargets( //
      int compoundId) async { //
    final json = await _rpc.callRpcFunctionReturningObject( //
          'finance_unit_targets', //
          {'p_compound_id': compoundId}, //
        ) ?? //
        const <String, dynamic>{}; //
    return [ //
      for (final building in json.readListOfMaps('buildings')) //
        FinanceBuildingTargetEntity( //
          id: building.readIntOrNull('id') ?? 0, //
          number: building.readStringOrDefault('number'), //
          zoneNameAr: building.readStringOrDefault('zone_name_a'), //
          zoneNameEn: building.readStringOrDefault('zone_name_e'), //
          units: [ //
            for (final unit in building.readListOfMaps('units')) //
              FinanceUnitTargetEntity( //
                id: unit.readIntOrNull('id') ?? 0, //
                name: unit.readStringOrDefault('name'), //
                unitType: unit.readStringOrDefault('unit_type'), //
                ownerName: unit.readStringOrNull('owner_name'), //
              ), //
          ], //
        ), //
    ]; //
  } //
}
