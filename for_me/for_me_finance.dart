import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/load_all.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_search.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_amount_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_bar_chart.dart';
import 'package:kmpndi_staff/core/widgets/app_bar_chart_bar_data.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_chip_scroll_row.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_document_row.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_data.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_list.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_ltr_text.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_pressable.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_storage_photo.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/staff_gate_notifications_screen.dart';
import 'package:kmpndi_staff/features/residents/domain/usecases/lift_service_restriction.dart';
import 'package:kmpndi_staff/features/residents/domain/usecases/restrict_unit_services.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Finance feature needs, created on first use.
void registerFinanceFeature() {
  serviceLocator
    ..registerLazySingleton<FinanceRemoteDataSource>(
      () => FinanceRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<FinanceRepository>(
      () => FinanceRepositoryImpl(serviceLocator<FinanceRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetFinanceHome(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceRows(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetRefundDetail(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => AcceptRefundException(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => RejectRefundException(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceDisputes(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceDisputeDetail(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => OpenFinanceDispute(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => DecideFinanceDispute(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceOverdueUnits(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceReports(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => PreviewFinanceInvoiceRun(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => IssueFinanceInvoiceRun(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceRegistrationReview(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => ConfirmFinanceRegistration(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => HoldFinanceRegistration(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(() =>
        GetFinanceBillDetailUseCase(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(() =>
        PostFinanceBillReminderUseCase(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(() =>
        GetFinancePaymentDetailUseCase(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(() =>
        GetFinanceRegistrationsUseCase(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(() =>
        GetFinanceUnitTargetsUseCase(serviceLocator<FinanceRepository>()));
}

class FinanceAmountRowEntity {
  const FinanceAmountRowEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.amount,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String amount;
}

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
    this.restrictionId,
  });

  final int unitId;
  final String? restrictionId;
  final String? unitName;
  final String? ownerName;
  final String? oldestDueOn;
  final int daysOverdue;
  final int overdueBills;
  final int overduePiastres;
  final int unitCount;
  final int totalPiastres;

  @override
  List<Object?> get props =>
      [unitId, overduePiastres, daysOverdue, restrictionId];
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
    this.alreadyBilled = 0,
    this.skipped = 0,
  });

  final int count;
  final int totalPiastres;
  final int alreadyBilled;
  final int skipped;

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

class FinanceDecisionEntity {
  const FinanceDecisionEntity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.title,
    required this.line,
    this.count = 0,
  });

  final String id;
  final FinanceDecisionKind kind;
  final IconData icon;
  final String title;
  final String line;
  final int count;
}

enum FinanceDecisionKind { refund, dispute, registration }

class FinanceIssueFormEntity {
  const FinanceIssueFormEntity({
    required this.period,
    required this.feeType,
    required this.dueOn,
    this.isAllOwners = true,
    this.buildings = const [],
    this.buildingId,
    this.unitIds = const [],
    this.query = '',
    this.preview,
    this.isPreviewLoading = false,
  });

  final String period;
  final String feeType;
  final DateTime dueOn;
  final bool isAllOwners;
  final List<FinanceBuildingTargetEntity> buildings;
  final int? buildingId;
  final List<int> unitIds;
  final String query;
  final FinanceInvoicePreviewEntity? preview;
  final bool isPreviewLoading;

  FinanceIssueFormEntity copyWith({
    String? period,
    String? feeType,
    DateTime? dueOn,
    bool? isAllOwners,
    List<FinanceBuildingTargetEntity>? buildings,
    int? buildingId,
    bool clearBuilding = false,
    List<int>? unitIds,
    String? query,
    FinanceInvoicePreviewEntity? preview,
    bool clearPreview = false,
    bool? isPreviewLoading,
  }) =>
      FinanceIssueFormEntity(
        period: period ?? this.period,
        feeType: feeType ?? this.feeType,
        dueOn: dueOn ?? this.dueOn,
        isAllOwners: isAllOwners ?? this.isAllOwners,
        buildings: buildings ?? this.buildings,
        buildingId: clearBuilding ? null : (buildingId ?? this.buildingId),
        unitIds: unitIds ?? this.unitIds,
        query: query ?? this.query,
        preview: clearPreview ? null : (preview ?? this.preview),
        isPreviewLoading: isPreviewLoading ?? this.isPreviewLoading,
      );
}

class FinanceOverdueOwnerEntity {
  const FinanceOverdueOwnerEntity(
      {required this.id,
      required this.letter,
      required this.title,
      required this.line,
      this.restrictionId});

  final String id;
  final String letter;
  final String title;
  final String line;
  final String? restrictionId;
}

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

class FinanceRegistrationRowEntity {
  const FinanceRegistrationRowEntity({
    required this.registrationId,
    required this.relationship,
    required this.openDuesPiastres,
    this.profileName,
    this.unitName,
    this.submittedAt,
  });

  final String registrationId;
  final String relationship;
  final int openDuesPiastres;
  final String? profileName;
  final String? unitName;
  final DateTime? submittedAt;
}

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

  ResultFuture<FinanceBillDetailEntity> getBillDetail(String billId);

  ResultVoid postBillReminder(String billId);

  ResultFuture<FinancePaymentDetailEntity> getPaymentDetail(String paymentId);

  ResultFuture<List<FinanceRegistrationRowEntity>> getRegistrations(
      int compoundId);

  ResultFuture<List<FinanceBuildingTargetEntity>> getUnitTargets(
      int compoundId);
}

/// accept_refund_exception.
class AcceptRefundException extends UseCase<void, String> {
  const AcceptRefundException(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(String params) => _repository.acceptRefundException(params);
}

class ConfirmFinanceRegistrationParams extends Equatable {
  const ConfirmFinanceRegistrationParams({
    required this.registrationId,
    required this.note,
    required this.expectedVersion,
  });

  final String registrationId;
  final String note;
  final int expectedVersion;

  @override
  List<Object?> get props => [registrationId, note, expectedVersion];
}

/// confirm_registration_finance.
class ConfirmFinanceRegistration
    extends UseCase<void, ConfirmFinanceRegistrationParams> {
  const ConfirmFinanceRegistration(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(ConfirmFinanceRegistrationParams params) =>
      _repository.confirmRegistrationFinance(
          registrationId: params.registrationId,
          note: params.note,
          expectedVersion: params.expectedVersion);
}

class DecideFinanceDisputeParams extends Equatable {
  const DecideFinanceDisputeParams({
    required this.disputeId,
    required this.decision,
    this.newAmountPiastres,
    required this.note,
  });

  final String disputeId;
  final String decision;
  final int? newAmountPiastres;
  final String note;

  @override
  List<Object?> get props => [disputeId, decision, newAmountPiastres, note];
}

/// decide_dispute.
class DecideFinanceDispute extends UseCase<void, DecideFinanceDisputeParams> {
  const DecideFinanceDispute(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(DecideFinanceDisputeParams params) =>
      _repository.decideDispute(
          disputeId: params.disputeId,
          decision: params.decision,
          newAmountPiastres: params.newAmountPiastres,
          note: params.note);
}

class GetFinanceBillDetailUseCase extends UseCase<FinanceBillDetailEntity, String> {
  const GetFinanceBillDetailUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<FinanceBillDetailEntity> call(String params) => financeRepository.getBillDetail(params);
}

/// dispute_detail.
class GetFinanceDisputeDetail
    extends UseCase<FinanceDisputeDetailEntity, String> {
  const GetFinanceDisputeDetail(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceDisputeDetailEntity> call(String params) =>
      _repository.getDisputeDetail(params);
}

class GetFinanceDisputesParams extends Equatable {
  const GetFinanceDisputesParams({
    required this.compoundId,
    required this.status,
  });

  final int compoundId;
  final String status;

  @override
  List<Object?> get props => [compoundId, status];
}

/// disputes_list.
class GetFinanceDisputes
    extends UseCase<List<FinanceDisputeRowEntity>, GetFinanceDisputesParams> {
  const GetFinanceDisputes(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<FinanceDisputeRowEntity>> call(
          GetFinanceDisputesParams params) =>
      _repository.getDisputes(
          compoundId: params.compoundId, status: params.status);
}

/// finance_home figures.
class GetFinanceHome extends UseCase<FinanceHomeEntity, int> {
  const GetFinanceHome(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceHomeEntity> call(int params) =>
      _repository.getHome(params);
}

class GetFinanceOverdueUnitsParams extends Equatable {
  const GetFinanceOverdueUnitsParams({
    required this.compoundId,
    required this.age,
  });

  final int compoundId;
  final String age;

  @override
  List<Object?> get props => [compoundId, age];
}

/// overdue_units.
class GetFinanceOverdueUnits extends UseCase<List<FinanceOverdueUnitRowEntity>,
    GetFinanceOverdueUnitsParams> {
  const GetFinanceOverdueUnits(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<FinanceOverdueUnitRowEntity>> call(
          GetFinanceOverdueUnitsParams params) =>
      _repository.getOverdueUnits(
          compoundId: params.compoundId, age: params.age);
}

class GetFinancePaymentDetailUseCase extends UseCase<FinancePaymentDetailEntity, String> {
  const GetFinancePaymentDetailUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<FinancePaymentDetailEntity> call(String params) => financeRepository.getPaymentDetail(params);
}

/// registration_review_data.
class GetFinanceRegistrationReview
    extends UseCase<FinanceRegistrationReviewEntity, String> {
  const GetFinanceRegistrationReview(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceRegistrationReviewEntity> call(String params) =>
      _repository.getRegistrationReview(params);
}

class GetFinanceRegistrationsUseCase extends UseCase<List<FinanceRegistrationRowEntity>, int> {
  const GetFinanceRegistrationsUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<List<FinanceRegistrationRowEntity>> call(int params) => financeRepository.getRegistrations(params);
}

class GetFinanceReportsParams extends Equatable {
  const GetFinanceReportsParams({
    required this.compoundId,
    required this.range,
  });

  final int compoundId;
  final String range;

  @override
  List<Object?> get props => [compoundId, range];
}

/// finance_reports.
class GetFinanceReports
    extends UseCase<FinanceReportEntity, GetFinanceReportsParams> {
  const GetFinanceReports(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceReportEntity> call(GetFinanceReportsParams params) =>
      _repository.getReports(
          compoundId: params.compoundId, range: params.range);
}

class GetFinanceRowsParams extends Equatable {
  const GetFinanceRowsParams({
    required this.compoundId,
    required this.kind,
    required this.filter,
  });

  final int compoundId;
  final FinanceListKind kind;
  final String filter;

  @override
  List<Object?> get props => [compoundId, kind, filter];
}

/// invoices_list, payments_list or refunds_list with their filter.
class GetFinanceRows
    extends UseCase<List<FinanceRowEntity>, GetFinanceRowsParams> {
  const GetFinanceRows(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<FinanceRowEntity>> call(GetFinanceRowsParams params) =>
      _repository.getRows(
          compoundId: params.compoundId,
          kind: params.kind,
          filter: params.filter);
}

class GetFinanceUnitTargetsUseCase extends UseCase<List<FinanceBuildingTargetEntity>, int> {
  const GetFinanceUnitTargetsUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<List<FinanceBuildingTargetEntity>> call(int params) => financeRepository.getUnitTargets(params);
}

/// refund_detail.
class GetRefundDetail extends UseCase<FinanceRefundDetailEntity, String> {
  const GetRefundDetail(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceRefundDetailEntity> call(String params) =>
      _repository.getRefund(params);
}

class HoldFinanceRegistrationParams extends Equatable {
  const HoldFinanceRegistrationParams({
    required this.registrationId,
    required this.note,
    required this.expectedVersion,
  });

  final String registrationId;
  final String note;
  final int expectedVersion;

  @override
  List<Object?> get props => [registrationId, note, expectedVersion];
}

/// hold_registration_finance.
class HoldFinanceRegistration
    extends UseCase<void, HoldFinanceRegistrationParams> {
  const HoldFinanceRegistration(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(HoldFinanceRegistrationParams params) =>
      _repository.holdRegistrationFinance(
          registrationId: params.registrationId,
          note: params.note,
          expectedVersion: params.expectedVersion);
}

class IssueFinanceInvoiceRunParams extends Equatable {
  const IssueFinanceInvoiceRunParams({
    required this.compoundId,
    required this.billType,
    required this.period,
    required this.periodStart,
    required this.dueOn,
    this.unitIds,
    required this.expectedCount,
    required this.expectedTotalPiastres,
  });

  final int compoundId;
  final String billType;
  final String period;
  final String periodStart;
  final String dueOn;
  final List<int>? unitIds;
  final int expectedCount;
  final int expectedTotalPiastres;

  @override
  List<Object?> get props => [
        compoundId,
        billType,
        period,
        periodStart,
        dueOn,
        unitIds,
        expectedCount,
        expectedTotalPiastres
      ];
}

/// issue_invoice_run.
class IssueFinanceInvoiceRun
    extends UseCase<void, IssueFinanceInvoiceRunParams> {
  const IssueFinanceInvoiceRun(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(IssueFinanceInvoiceRunParams params) =>
      _repository.issueInvoiceRun(
          compoundId: params.compoundId,
          billType: params.billType,
          period: params.period,
          periodStart: params.periodStart,
          dueOn: params.dueOn,
          unitIds: params.unitIds,
          expectedCount: params.expectedCount,
          expectedTotalPiastres: params.expectedTotalPiastres);
}

/// open_dispute.
class OpenFinanceDispute extends UseCase<void, String> {
  const OpenFinanceDispute(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(String params) => _repository.openDispute(params);
}

class PostFinanceBillReminderUseCase extends UseCase<void, String> {
  const PostFinanceBillReminderUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<void> call(String params) => financeRepository.postBillReminder(params);
}

class PreviewFinanceInvoiceRunParams extends Equatable {
  const PreviewFinanceInvoiceRunParams({
    required this.compoundId,
    required this.billType,
    required this.period,
    required this.periodStart,
    required this.dueOn,
    this.unitIds,
  });

  final int compoundId;
  final String billType;
  final String period;
  final String periodStart;
  final String dueOn;
  final List<int>? unitIds;

  @override
  List<Object?> get props =>
      [compoundId, billType, period, periodStart, dueOn, unitIds];
}

/// preview_invoice_run.
class PreviewFinanceInvoiceRun extends UseCase<FinanceInvoicePreviewEntity,
    PreviewFinanceInvoiceRunParams> {
  const PreviewFinanceInvoiceRun(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceInvoicePreviewEntity> call(
          PreviewFinanceInvoiceRunParams params) =>
      _repository.previewInvoiceRun(
          compoundId: params.compoundId,
          billType: params.billType,
          period: params.period,
          periodStart: params.periodStart,
          dueOn: params.dueOn,
          unitIds: params.unitIds);
}

class RejectRefundExceptionParams extends Equatable {
  const RejectRefundExceptionParams({
    required this.refundId,
    required this.reason,
  });

  final String refundId;
  final String reason;

  @override
  List<Object?> get props => [refundId, reason];
}

/// reject_refund_exception.
class RejectRefundException extends UseCase<void, RejectRefundExceptionParams> {
  const RejectRefundException(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(RejectRefundExceptionParams params) => _repository
      .rejectRefundException(refundId: params.refundId, reason: params.reason);
}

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

  Future<FinanceBillDetailEntity> getBillDetail(String billId);

  Future<void> postBillReminder(String billId);

  Future<FinancePaymentDetailEntity> getPaymentDetail(String paymentId);

  Future<List<FinanceRegistrationRowEntity>> getRegistrations(int compoundId);

  Future<List<FinanceBuildingTargetEntity>> getUnitTargets(int compoundId);
}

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
          restrictionId: row.readStringOrNull('restriction_id'),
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
      alreadyBilled: json.readIntOrNull('already_billed') ?? 0,
      skipped: json.readListOfMaps('skipped').length,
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

  @override
  Future<FinanceBillDetailEntity> getBillDetail(String billId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'bill_detail',
          {'p_bill_id': billId},
        ) ??
        const <String, dynamic>{};
    return FinanceBillDetailEntity(
      billId: json.readStringOrNull('bill_id') ?? billId,
      number: json.readStringOrDefault('number'),
      billType: json.readStringOrDefault('bill_type', 'other'),
      status: json.readStringOrDefault('status', 'open'),
      amountPiastres: json.readIntOrNull('amount_piastres') ?? 0,
      balancePiastres: json.readIntOrNull('balance_piastres') ?? 0,
      isOverdue: json.readBoolOrDefault('is_overdue'),
      hasOpenDispute: json.readBoolOrDefault('has_open_dispute'),
      unitName: json.readStringOrNull('unit_name'),
      titleAr: json.readStringOrNull('title_a'),
      titleEn: json.readStringOrNull('title_e'),
      periodStart: json.readStringOrNull('period_start'),
      periodEnd: json.readStringOrNull('period_end'),
      dueOn: json.readStringOrNull('due_on'),
      payer: json.readStringOrNull('payer'),
      lines: [
        for (final line in json.readListOfMaps('lines'))
          FinanceBillLineEntity(
            labelAr: line.readStringOrDefault('label_a'),
            labelEn: line.readStringOrDefault('label_e'),
            amountPiastres: line.readIntOrNull('amount_piastres') ?? 0,
          ),
      ],
      events: [
        for (final event in json.readListOfMaps('timeline'))
          FinanceBillEventEntity(
            kind: event.readStringOrDefault('kind'),
            at: event.readLocalDateTimeOrNull('at'),
          ),
      ],
    );
  }

  @override
  Future<void> postBillReminder(String billId) =>
      _rpc.callRpcFunction('send_bill_reminder', {'p_bill_id': billId});

  @override
  Future<FinancePaymentDetailEntity> getPaymentDetail(String paymentId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'payment_detail',
          {'p_payment_id': paymentId},
        ) ??
        const <String, dynamic>{};
    return FinancePaymentDetailEntity(
      paymentId: json.readStringOrNull('payment_id') ?? paymentId,
      status: json.readStringOrDefault('status'),
      amountPiastres: json.readIntOrNull('amount_piastres') ?? 0,
      feePiastres: json.readIntOrNull('fee_piastres') ?? 0,
      totalPiastres: json.readIntOrNull('total_piastres') ?? 0,
      purpose: json.readStringOrNull('purpose'),
      method: json.readStringOrNull('method'),
      receiptNumber: json.readStringOrNull('receipt_number'),
      payerName: json.readStringOrNull('payer_name'),
      unitName: json.readStringOrNull('unit_name'),
      failureCode: json.readStringOrNull('failure_code'),
      createdAt: json.readLocalDateTimeOrNull('created_at'),
      succeededAt: json.readLocalDateTimeOrNull('succeeded_at'),
      bills: [
        for (final bill in json.readListOfMaps('bills'))
          FinancePaidBillEntity(
            billId: bill.readStringOrDefault('bill_id'),
            number: bill.readStringOrDefault('number'),
            amountPiastres: bill.readIntOrNull('amount_piastres') ?? 0,
            titleAr: bill.readStringOrNull('title_a'),
            titleEn: bill.readStringOrNull('title_e'),
          ),
      ],
    );
  }

  @override
  Future<List<FinanceRegistrationRowEntity>> getRegistrations(
      int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'finance_registrations_list',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        FinanceRegistrationRowEntity(
          registrationId: row.readStringOrDefault('registration_id'),
          relationship: row.readStringOrDefault('relationship'),
          openDuesPiastres: row.readIntOrNull('open_dues_piastres') ?? 0,
          profileName: row.readStringOrNull('profile_name'),
          unitName: row.readStringOrNull('unit_name'),
          submittedAt: row.readLocalDateTimeOrNull('submitted_at'),
        ),
    ];
  }

  @override
  Future<List<FinanceBuildingTargetEntity>> getUnitTargets(
      int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'finance_unit_targets',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return [
      for (final building in json.readListOfMaps('buildings'))
        FinanceBuildingTargetEntity(
          id: building.readIntOrNull('id') ?? 0,
          number: building.readStringOrDefault('number'),
          zoneNameAr: building.readStringOrDefault('zone_name_a'),
          zoneNameEn: building.readStringOrDefault('zone_name_e'),
          units: [
            for (final unit in building.readListOfMaps('units'))
              FinanceUnitTargetEntity(
                id: unit.readIntOrNull('id') ?? 0,
                name: unit.readStringOrDefault('name'),
                unitType: unit.readStringOrDefault('unit_type'),
                ownerName: unit.readStringOrNull('owner_name'),
              ),
          ],
        ),
    ];
  }
}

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

  @override
  ResultFuture<FinanceBillDetailEntity> getBillDetail(String billId) =>
      runAndCatchFailure(() => _remote.getBillDetail(billId));

  @override
  ResultVoid postBillReminder(String billId) =>
      runAndCatchFailure(() => _remote.postBillReminder(billId));

  @override
  ResultFuture<FinancePaymentDetailEntity> getPaymentDetail(
          String paymentId) =>
      runAndCatchFailure(() => _remote.getPaymentDetail(paymentId));

  @override
  ResultFuture<List<FinanceRegistrationRowEntity>> getRegistrations(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getRegistrations(compoundId));

  @override
  ResultFuture<List<FinanceBuildingTargetEntity>> getUnitTargets(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getUnitTargets(compoundId));
}

const List<String> financeDisputeDecisionCodes = ['cancel', 'reduce', 'reject'];

const List<String> financeIssuePeriodCodes = ['monthly', 'quarterly', 'yearly'];

const List<String> financeIssueFeeTypeCodes = [
  'maintenance_fee',
  'club_fee',
  'parking_permit',
];

const List<String> financePaymentRangeCodes = ['today', 'week', 'month', 'all'];

String getMoneyText(int piastres) => formatMoney(piastres / 100);

String getLocalizedText({
  required String? arabic,
  required String? english,
  required String languageCode,
}) {
  final ar = arabic ?? '';
  final en = english ?? '';
  return languageCode == 'en'
      ? (en.isNotEmpty ? en : ar)
      : (ar.isNotEmpty ? ar : en);
}

String getDateText(DateTime? moment, String languageCode) {
  if (moment == null) return '';
  return '${dayAndDateOf(moment, languageCode)} '
      '${formatClock(clockOf(moment))}';
}

String getRelationshipText(String relationship) => switch (relationship) {
      'owner_landlord' => LocaleKeys.financeRegistrationsOwnerLandlord.tr(),
      'company_admin' => LocaleKeys.financeRegistrationsCompanyAdmin.tr(),
      _ => LocaleKeys.financeRegistrationsOwnerOccupier.tr(),
    };

String getRegistrationDuesText(int openDuesPiastres) => openDuesPiastres == 0
    ? LocaleKeys.financeRegistrationsNoDues.tr()
    : LocaleKeys.financeRegistrationsDues
        .tr(namedArgs: {'amount': getMoneyText(openDuesPiastres)});

String getDisputeDecisionTitle(String decision) => switch (decision) {
      'cancel' => LocaleKeys.financeDisputeV2ChipCancel.tr(),
      'reduce' => LocaleKeys.financeDisputeV2ChipReduce.tr(),
      _ => LocaleKeys.financeDisputeV2ChipReject.tr(),
    };

IconData getDisputeDecisionIcon(String decision) => switch (decision) {
      'cancel' => AppIcons.circleX,
      'reduce' => AppIcons.percent,
      _ => AppIcons.ban,
    };

String getDisputeDecisionLine(String decision) => switch (decision) {
      'cancel' => LocaleKeys.financeDisputeCancelLine.tr(),
      'reduce' => LocaleKeys.financeDisputeV2ReduceLine.tr(),
      _ => LocaleKeys.financeDisputeRejectLine.tr(),
    };

String getDisputeReasonText(String? reason) => switch (reason) {
      'amount_wrong' => LocaleKeys.financeBackendReasonAmountWrong.tr(),
      'already_paid' => LocaleKeys.financeBackendReasonAlreadyPaid.tr(),
      'not_my_unit' => LocaleKeys.financeBackendReasonNotMyUnit.tr(),
      'service_not_provided' =>
        LocaleKeys.financeBackendReasonServiceNotProvided.tr(),
      _ => LocaleKeys.financeBackendReasonOther.tr(),
    };

bool getIsDisputeAnswered(FinanceDisputeDetailEntity detail) =>
    detail.decision != null || detail.status != 'new';

String getDisputeDecidedText(FinanceDisputeDetailEntity detail) =>
    switch (detail.decision) {
      'cancel' => LocaleKeys.financeDisputeV2DecidedCancel.tr(),
      'reduce' => LocaleKeys.financeDisputeV2DecidedReduce.tr(
          namedArgs: {'amount': getMoneyText(detail.newAmountPiastres ?? 0)}),
      'reject' => LocaleKeys.financeDisputeV2DecidedReject.tr(),
      _ => LocaleKeys.financeDisputeV2Answered.tr(),
    };

int? getPiastresOf(String text) {
  final parsed = double.tryParse(
      text.trim().replaceAll(',', '').replaceAll('٫', '.'));
  if (parsed == null) return null;
  return (parsed * 100).round();
}

String? getDisputeDecisionMissingMessage({
  required String decision,
  required String amountText,
  required String note,
  required int balancePiastres,
}) {
  if (decision == 'reduce') {
    final newAmount = getPiastresOf(amountText);
    if (newAmount == null || newAmount <= 0 || newAmount >= balancePiastres) {
      return LocaleKeys.financeDisputeV2AmountInvalid
          .tr(namedArgs: {'amount': getMoneyText(balancePiastres)});
    }
  }
  if (decision == 'reject' && note.trim().isEmpty) {
    return LocaleKeys.financeDisputeV2NoteRequired.tr();
  }
  return null;
}

String getBillStatusText(FinanceBillDetailEntity bill) => bill.isOverdue
    ? LocaleKeys.financeBillV2Overdue.tr()
    : switch (bill.status) {
        'paid' => LocaleKeys.financeBillV2Paid.tr(),
        'cancelled' => LocaleKeys.financeBillV2Cancelled.tr(),
        _ => LocaleKeys.financeBillV2Open.tr(),
      };

IconData getBillStatusIcon(FinanceBillDetailEntity bill) => bill.isOverdue
    ? AppIcons.clockAlert
    : switch (bill.status) {
        'paid' => AppIcons.circleCheck,
        'cancelled' => AppIcons.ban,
        _ => AppIcons.clock,
      };

String getBillEventText(String kind) => switch (kind) {
      'reminded' => LocaleKeys.financeBillV2Reminded.tr(),
      'adjusted' => LocaleKeys.financeBillV2Adjusted.tr(),
      'paid' => LocaleKeys.financeBillV2PaidEvent.tr(),
      _ => LocaleKeys.financeBillV2Issued.tr(),
    };

IconData getBillEventIcon(String kind) => switch (kind) {
      'reminded' => AppIcons.bell,
      'adjusted' => AppIcons.percent,
      'paid' => AppIcons.circleCheck,
      _ => AppIcons.fileText,
    };

String getBillPeriodText(FinanceBillDetailEntity bill) =>
    [bill.periodStart, bill.periodEnd]
        .whereType<String>()
        .map(ltrIsolate)
        .join(' – ');

bool getCanRemindBill(FinanceBillDetailEntity bill) => bill.status == 'open';

String getPaymentMethodText(String? method) => switch (method) {
      'card' => LocaleKeys.financeBackendMethodCard.tr(),
      'wallet' => LocaleKeys.financeBackendMethodWallet.tr(),
      'apple_pay' => 'Apple Pay',
      'google_pay' => 'Google Pay',
      'deposit' => LocaleKeys.financeBackendMethodDeposit.tr(),
      _ => '',
    };

String getPaymentPurposeText(String? purpose) => switch (purpose) {
      'bills' => LocaleKeys.financeBackendPurposeBills.tr(),
      'booking' => LocaleKeys.financeBackendPurposeBooking.tr(),
      'deposit_topup' => LocaleKeys.financeBackendPurposeTopup.tr(),
      _ => '',
    };

String getPaymentStatusText(String status) => switch (status) {
      'succeeded' => LocaleKeys.financePaymentV2Succeeded.tr(),
      'failed' => LocaleKeys.financePaymentV2Failed.tr(),
      _ => LocaleKeys.financePaymentV2Pending.tr(),
    };

IconData getPaymentStatusIcon(String status) => switch (status) {
      'succeeded' => AppIcons.circleCheck,
      'failed' => AppIcons.circleX,
      _ => AppIcons.clock,
    };

String getPaidBillTitle(FinancePaidBillEntity bill, String languageCode) {
  final title = getLocalizedText(
      arabic: bill.titleAr, english: bill.titleEn, languageCode: languageCode);
  return title.isEmpty ? bill.number : title;
}

String getFeeTypeText(String code) => switch (code) {
      'club_fee' => LocaleKeys.financeIssueV2ChipClub.tr(),
      'parking_permit' => LocaleKeys.financeIssueV2ChipParking.tr(),
      _ => LocaleKeys.financeIssueV2ChipMaintenance.tr(),
    };

IconData getFeeTypeIcon(String code) => switch (code) {
      'club_fee' => AppIcons.dumbbell,
      'parking_permit' => AppIcons.car,
      _ => AppIcons.wrench,
    };

String getPeriodText(String code) => switch (code) {
      'quarterly' => LocaleKeys.financeIssueQuarterly.tr(),
      'yearly' => LocaleKeys.financeIssueYearly.tr(),
      _ => LocaleKeys.financeIssueMonthly.tr(),
    };

String getIsoDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime getDefaultDueDate(DateTime today) =>
    DateTime(today.year, today.month + 1, 10);

DateTime getPeriodStart({required String period, required DateTime dueOn}) =>
    switch (period) {
      'quarterly' =>
        DateTime(dueOn.year, ((dueOn.month - 1) ~/ 3) * 3 + 1, 1),
      'yearly' => DateTime(dueOn.year, 1, 1),
      _ => DateTime(dueOn.year, dueOn.month, 1),
    };

String getBuildingName(String number) =>
    LocaleKeys.financeIssueV2BuildingName.tr(namedArgs: {'number': number});

String getBuildingZoneText(
        FinanceBuildingTargetEntity building, String languageCode) =>
    getLocalizedText(
        arabic: building.zoneNameAr,
        english: building.zoneNameEn,
        languageCode: languageCode);

FinanceBuildingTargetEntity? getBuildingOf(
  List<FinanceBuildingTargetEntity> buildings,
  int? buildingId,
) {
  for (final building in buildings) {
    if (building.id == buildingId) return building;
  }
  return null;
}

List<FinanceUnitTargetEntity> getVisibleUnits(
  List<FinanceUnitTargetEntity> units,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return units;
  return [
    for (final unit in units)
      if (unit.name.toLowerCase().contains(text) ||
          (unit.ownerName ?? '').toLowerCase().contains(text))
        unit,
  ];
}

List<int> getToggledIds(List<int> ids, int id) => [
      for (final item in ids)
        if (item != id) item,
      if (!ids.contains(id)) id,
    ];

String getChosenUnitsText(int count) => LocaleKeys.financeIssueV2ChosenCount
    .tr(namedArgs: {'count': ltrIsolate('$count')});

List<(FinanceUnitTargetEntity, FinanceBuildingTargetEntity)> getMatchingUnits(
  List<FinanceBuildingTargetEntity> buildings,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return const [];
  return [
    for (final building in buildings)
      for (final unit in building.units)
        if (unit.name.toLowerCase().contains(text) ||
            (unit.ownerName ?? '').toLowerCase().contains(text) ||
            building.number.toLowerCase().contains(text))
          (unit, building),
  ];
}

class FinanceBillCubit extends Cubit<FinanceBillState> {
  FinanceBillCubit(
    this.getFinanceBillDetailUseCase,
    this.postFinanceBillReminderUseCase, {
    required this.billId,
  }) : super(const FinanceBillInitialState());

  final GetFinanceBillDetailUseCase getFinanceBillDetailUseCase;
  final PostFinanceBillReminderUseCase postFinanceBillReminderUseCase;
  final String billId;

  Future<void> getBill() async {
    if (state.bill == null) emit(const FinanceBillLoadingState());
    final result = await getFinanceBillDetailUseCase(billId);
    result.fold(
      (failure) =>
          emit(FinanceBillFailureState(message: failure.toLocalizedMessage())),
      (bill) => emit(FinanceBillSuccessState(bill: bill)),
    );
  }

  Future<void> postReminder() async {
    emit(FinanceBillRemindLoadingState(bill: state.bill));
    final result = await postFinanceBillReminderUseCase(billId);
    result.fold(
      (failure) => emit(FinanceBillRemindFailureState(
          message: failure.toLocalizedMessage(), bill: state.bill)),
      (_) => emit(FinanceBillRemindSuccessState(bill: state.bill)),
    );
  }
}

sealed class FinanceBillState {
  const FinanceBillState({this.bill});

  final FinanceBillDetailEntity? bill;
}

final class FinanceBillInitialState extends FinanceBillState {
  const FinanceBillInitialState();
}

final class FinanceBillLoadingState extends FinanceBillState {
  const FinanceBillLoadingState();
}

final class FinanceBillSuccessState extends FinanceBillState {
  const FinanceBillSuccessState({required super.bill});
}

final class FinanceBillFailureState extends FinanceBillState {
  const FinanceBillFailureState({required this.message});

  final String message;
}

final class FinanceBillRemindLoadingState extends FinanceBillState {
  const FinanceBillRemindLoadingState({required super.bill});
}

final class FinanceBillRemindSuccessState extends FinanceBillState {
  const FinanceBillRemindSuccessState({required super.bill});
}

final class FinanceBillRemindFailureState extends FinanceBillState {
  const FinanceBillRemindFailureState(
      {required this.message, required super.bill});

  final String message;
}

class FinanceDisputeCubit extends Cubit<FinanceDisputeState> {
  FinanceDisputeCubit(
    this.getFinanceDisputeDetail,
    this.openFinanceDispute,
    this.decideFinanceDispute, {
    required this.disputeId,
  }) : super(FinanceDisputeInitialState(
            decision: financeDisputeDecisionCodes.first));

  final GetFinanceDisputeDetail getFinanceDisputeDetail;
  final OpenFinanceDispute openFinanceDispute;
  final DecideFinanceDispute decideFinanceDispute;
  final String disputeId;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  Future<void> getDetail() async {
    emit(FinanceDisputeLoadingState(decision: state.decision));
    final result = await getFinanceDisputeDetail(disputeId);
    result.fold(
      (failure) => emit(FinanceDisputeFailureState(
          message: failure.toLocalizedMessage(), decision: state.decision)),
      (detail) {
        emit(FinanceDisputeSuccessState(
            decision: state.decision, detail: detail));
        if (detail.status == 'new') openFinanceDispute(disputeId);
      },
    );
  }

  void selectDecision(String decision) => emit(
      FinanceDisputeSuccessState(decision: decision, detail: state.detail));

  Future<void> postDecision() async {
    final detail = state.detail;
    if (detail == null) return;
    final missingMessage = getDisputeDecisionMissingMessage(
      decision: state.decision,
      amountText: amountController.text,
      note: noteController.text,
      balancePiastres: detail.balancePiastres,
    );
    if (missingMessage != null) {
      emit(FinanceDisputeSendFailureState(
          message: missingMessage, decision: state.decision, detail: detail));
      return;
    }
    emit(FinanceDisputeSendLoadingState(
        decision: state.decision, detail: detail));
    final result = await decideFinanceDispute(DecideFinanceDisputeParams(
      disputeId: disputeId,
      decision: state.decision,
      newAmountPiastres: state.decision == 'reduce'
          ? getPiastresOf(amountController.text)
          : null,
      note: noteController.text,
    ));
    result.fold(
      (failure) => emit(FinanceDisputeSendFailureState(
          message: failure.toLocalizedMessage(),
          decision: state.decision,
          detail: detail)),
      (_) => emit(FinanceDisputeSendSuccessState(
          decision: state.decision, detail: detail)),
    );
  }

  @override
  Future<void> close() {
    amountController.dispose();
    noteController.dispose();
    return super.close();
  }
}

sealed class FinanceDisputeState {
  const FinanceDisputeState({required this.decision, this.detail});

  final String decision;
  final FinanceDisputeDetailEntity? detail;
}

final class FinanceDisputeInitialState extends FinanceDisputeState {
  const FinanceDisputeInitialState({required super.decision});
}

final class FinanceDisputeLoadingState extends FinanceDisputeState {
  const FinanceDisputeLoadingState({required super.decision});
}

final class FinanceDisputeSuccessState extends FinanceDisputeState {
  const FinanceDisputeSuccessState(
      {required super.decision, required super.detail});
}

final class FinanceDisputeFailureState extends FinanceDisputeState {
  const FinanceDisputeFailureState(
      {required this.message, required super.decision});

  final String message;
}

final class FinanceDisputeSendLoadingState extends FinanceDisputeState {
  const FinanceDisputeSendLoadingState(
      {required super.decision, required super.detail});
}

final class FinanceDisputeSendSuccessState extends FinanceDisputeState {
  const FinanceDisputeSendSuccessState(
      {required super.decision, required super.detail});
}

final class FinanceDisputeSendFailureState extends FinanceDisputeState {
  const FinanceDisputeSendFailureState({
    required this.message,
    required super.decision,
    required super.detail,
  });

  final String message;
}

class FinanceIssueCubit extends Cubit<FinanceIssueState> {
  FinanceIssueCubit(
    this.getFinanceUnitTargetsUseCase,
    this.previewFinanceInvoiceRun,
    this.issueFinanceInvoiceRun, {
    required DateTime today,
  }) : super(FinanceIssueInitialState(
          form: FinanceIssueFormEntity(
            period: financeIssuePeriodCodes.first,
            feeType: financeIssueFeeTypeCodes.first,
            dueOn: getDefaultDueDate(today),
          ),
        )) {
    searchController.addListener(_putQuery);
  }

  final GetFinanceUnitTargetsUseCase getFinanceUnitTargetsUseCase;
  final PreviewFinanceInvoiceRun previewFinanceInvoiceRun;
  final IssueFinanceInvoiceRun issueFinanceInvoiceRun;

  final TextEditingController searchController = TextEditingController();
  int _previewRequest = 0;

  Future<void> getTargets() async {
    final result = await StaffCompound.run(getFinanceUnitTargetsUseCase.call);
    result.fold(
      (failure) => emit(FinanceIssueFailureState(
          message: failure.toLocalizedMessage(), form: state.form)),
      (buildings) => emit(FinanceIssueSuccessState(
          form: state.form.copyWith(buildings: buildings))),
    );
    await getPreview();
  }

  void selectPeriod(String period) =>
      _putForm(state.form.copyWith(period: period));

  void selectFeeType(String feeType) =>
      _putForm(state.form.copyWith(feeType: feeType));

  void putDueOn(DateTime dueOn) => _putForm(state.form.copyWith(dueOn: dueOn));

  void selectAllOwners(bool isAllOwners) =>
      _putForm(state.form.copyWith(isAllOwners: isAllOwners));

  void selectBuilding(int buildingId) {
    searchController.clear();
    _putForm(state.form.copyWith(buildingId: buildingId, query: ''));
  }

  void toggleUnit(int unitId) => _putForm(state.form
      .copyWith(unitIds: getToggledIds(state.form.unitIds, unitId)));

  void _putQuery() => emit(FinanceIssueSuccessState(
      form: state.form.copyWith(query: searchController.text)));

  void _putForm(FinanceIssueFormEntity form) {
    emit(FinanceIssueSuccessState(form: form.copyWith(clearPreview: true)));
    getPreview();
  }

  Future<void> getPreview() async {
    final form = state.form;
    if (!form.isAllOwners && form.unitIds.isEmpty) return;
    final request = ++_previewRequest;
    emit(FinanceIssueSuccessState(form: form.copyWith(isPreviewLoading: true)));
    final result = await StaffCompound.run(
      (compoundId) => previewFinanceInvoiceRun(PreviewFinanceInvoiceRunParams(
        compoundId: compoundId,
        billType: form.feeType,
        period: form.period,
        periodStart: getIsoDate(
            getPeriodStart(period: form.period, dueOn: form.dueOn)),
        dueOn: getIsoDate(form.dueOn),
        unitIds: form.isAllOwners ? null : form.unitIds,
      )),
    );
    if (request != _previewRequest) return;
    result.fold(
      (failure) => emit(FinanceIssueFailureState(
          message: failure.toLocalizedMessage(),
          form: state.form.copyWith(isPreviewLoading: false))),
      (preview) => emit(FinanceIssueSuccessState(
          form: state.form
              .copyWith(preview: preview, isPreviewLoading: false))),
    );
  }

  Future<void> postIssue() async {
    final form = state.form;
    final preview = form.preview;
    if (preview == null || preview.count == 0) return;
    emit(FinanceIssueIssueLoadingState(form: form));
    final result = await StaffCompound.run(
      (compoundId) => issueFinanceInvoiceRun(IssueFinanceInvoiceRunParams(
        compoundId: compoundId,
        billType: form.feeType,
        period: form.period,
        periodStart: getIsoDate(
            getPeriodStart(period: form.period, dueOn: form.dueOn)),
        dueOn: getIsoDate(form.dueOn),
        unitIds: form.isAllOwners ? null : form.unitIds,
        expectedCount: preview.count,
        expectedTotalPiastres: preview.totalPiastres,
      )),
    );
    result.fold(
      (failure) => emit(FinanceIssueFailureState(
          message: failure.toLocalizedMessage(), form: form)),
      (_) => emit(FinanceIssueIssueSuccessState(form: form)),
    );
  }

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }
}

sealed class FinanceIssueState {
  const FinanceIssueState({required this.form});

  final FinanceIssueFormEntity form;
}

final class FinanceIssueInitialState extends FinanceIssueState {
  const FinanceIssueInitialState({required super.form});
}

final class FinanceIssueSuccessState extends FinanceIssueState {
  const FinanceIssueSuccessState({required super.form});
}

final class FinanceIssueFailureState extends FinanceIssueState {
  const FinanceIssueFailureState({required this.message, required super.form});

  final String message;
}

final class FinanceIssueIssueLoadingState extends FinanceIssueState {
  const FinanceIssueIssueLoadingState({required super.form});
}

final class FinanceIssueIssueSuccessState extends FinanceIssueState {
  const FinanceIssueIssueSuccessState({required super.form});
}

class FinancePaymentCubit extends Cubit<FinancePaymentState> {
  FinancePaymentCubit(this.getFinancePaymentDetailUseCase,
      {required this.paymentId})
      : super(const FinancePaymentInitialState());

  final GetFinancePaymentDetailUseCase getFinancePaymentDetailUseCase;
  final String paymentId;

  Future<void> getPayment() async {
    emit(const FinancePaymentLoadingState());
    final result = await getFinancePaymentDetailUseCase(paymentId);
    result.fold(
      (failure) => emit(
          FinancePaymentFailureState(message: failure.toLocalizedMessage())),
      (payment) => emit(FinancePaymentSuccessState(payment: payment)),
    );
  }
}

sealed class FinancePaymentState {
  const FinancePaymentState();
}

final class FinancePaymentInitialState extends FinancePaymentState {
  const FinancePaymentInitialState();
}

final class FinancePaymentLoadingState extends FinancePaymentState {
  const FinancePaymentLoadingState();
}

final class FinancePaymentSuccessState extends FinancePaymentState {
  const FinancePaymentSuccessState({required this.payment});

  final FinancePaymentDetailEntity payment;
}

final class FinancePaymentFailureState extends FinancePaymentState {
  const FinancePaymentFailureState({required this.message});

  final String message;
}

class FinanceRegistrationsCubit extends Cubit<FinanceRegistrationsState> {
  FinanceRegistrationsCubit(this.getFinanceRegistrationsUseCase)
      : super(const FinanceRegistrationsInitialState());

  final GetFinanceRegistrationsUseCase getFinanceRegistrationsUseCase;

  Future<void> getRegistrations() async {
    if (state is! FinanceRegistrationsSuccessState) {
      emit(const FinanceRegistrationsLoadingState());
    }
    final result =
        await StaffCompound.run(getFinanceRegistrationsUseCase.call);
    result.fold(
      (failure) => emit(
          FinanceRegistrationsFailureState(message: failure.toLocalizedMessage())),
      (rows) => emit(rows.isEmpty
          ? const FinanceRegistrationsEmptyState()
          : FinanceRegistrationsSuccessState(rows: rows)),
    );
  }
}

sealed class FinanceRegistrationsState {
  const FinanceRegistrationsState();
}

final class FinanceRegistrationsInitialState extends FinanceRegistrationsState {
  const FinanceRegistrationsInitialState();
}

final class FinanceRegistrationsLoadingState extends FinanceRegistrationsState {
  const FinanceRegistrationsLoadingState();
}

final class FinanceRegistrationsSuccessState extends FinanceRegistrationsState {
  const FinanceRegistrationsSuccessState({required this.rows});

  final List<FinanceRegistrationRowEntity> rows;
}

final class FinanceRegistrationsEmptyState extends FinanceRegistrationsState {
  const FinanceRegistrationsEmptyState();
}

final class FinanceRegistrationsFailureState extends FinanceRegistrationsState {
  const FinanceRegistrationsFailureState({required this.message});

  final String message;
}

abstract final class FinanceRoutes {
  static const String home = '/finance/home';
  static const String invoices = '/finance/invoices';
  static const String payments = '/finance/payments';
  static const String issueSegment = 'issue';
  static const String issue = '$home/$issueSegment';
  static const String idParam = 'id';
  static const String invoiceSegment = 'invoice/:$idParam';
  static const String refunds = '/finance/refunds';
  static const String paymentSegment = 'payment/:$idParam';
  static const String refundSegment = 'refund/:$idParam';
  static const String more = '/finance/more';
  static const String disputesSegment = 'disputes';
  static const String disputes = '$more/$disputesSegment';
  static const String disputeSegment = 'dispute/:$idParam';
  static const String overdueSegment = 'overdue';
  static const String overdue = '$more/$overdueSegment';
  static const String reportsSegment = 'reports';
  static const String reports = '$more/$reportsSegment';
  static const String registrationSegment = 'registration/:$idParam';
  static const String registrationsSegment = 'registrations';
  static const String registrations = '$home/$registrationsSegment';
  static const String notificationsSegment = 'notifications';
  static const String notifications = '$home/$notificationsSegment';

  static String invoice(String id) => '$invoices/invoice/$id';

  static String payment(String id) => '$payments/payment/$id';

  static String refund(String id) => '$refunds/refund/$id';

  static String homeRefund(String id) => '$home/refund/$id';

  static String dispute(String id) => '$disputes/dispute/$id';

  static String homeDispute(String id) => '$home/dispute/$id';

  static String registration(String id) => '$home/registration/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffFinanceHomeScreen()
            : const FinanceHomeScreen();
      case 'invoices':
        return AppEnv.hasBackend
            ? const StaffFinanceListScreen(kind: FinanceListKind.invoices)
            : const FinanceInvoicesScreen();
      case 'payments':
        return AppEnv.hasBackend
            ? const StaffFinanceListScreen(kind: FinanceListKind.payments)
            : const FinancePaymentsScreen();
      case 'refunds':
        return AppEnv.hasBackend
            ? const StaffFinanceListScreen(kind: FinanceListKind.refunds)
            : const FinanceRefundsScreen();
      case 'more':
        return const FinanceMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: issueSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const FinanceIssuePage()
                : const FinanceIssueScreen(),
          ),
          GoRoute(
            path: registrationsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const FinanceRegistrationsPage(),
          ),
          GoRoute(
            path: notificationsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const StaffGateNotificationsScreen(),
          ),
          _refundRoute(rootNavigatorKey),
          _disputeRoute(rootNavigatorKey),
          GoRoute(
            path: registrationSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffFinanceRegistrationScreen(registrationId: _id(state))
                : FinanceRegistrationScreen(registrationId: _id(state)),
          ),
        ],
      'invoices' => [
          GoRoute(
            path: invoiceSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? FinanceBillPage(billId: _id(state))
                : FinanceInvoiceScreen(invoiceId: _id(state)),
          ),
        ],
      'payments' => [
          GoRoute(
            path: paymentSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? FinancePaymentPage(paymentId: _id(state))
                : FinancePaymentScreen(paymentId: _id(state)),
          ),
        ],
      'refunds' => [_refundRoute(rootNavigatorKey)],
      'more' => [
          GoRoute(
            path: disputesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFinanceDisputesScreen()
                : const FinanceDisputesScreen(),
            routes: [_disputeRoute(rootNavigatorKey)],
          ),
          GoRoute(
            path: overdueSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFinanceOverdueScreen()
                : const FinanceOverdueScreen(),
          ),
          GoRoute(
            path: reportsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFinanceReportsScreen()
                : const FinanceReportsScreen(),
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _refundRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: refundSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffFinanceRefundScreen(refundId: _id(state))
            : FinanceRefundScreen(refundId: _id(state)),
      );

  static GoRoute _disputeRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: disputeSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? FinanceDisputePage(disputeId: _id(state))
            : FinanceDisputeScreen(disputeId: _id(state)),
      );
}

class FinanceBillPage extends StatelessWidget {
  const FinanceBillPage({super.key, required this.billId});

  final String billId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceBillCubit(
        serviceLocator<GetFinanceBillDetailUseCase>(),
        serviceLocator<PostFinanceBillReminderUseCase>(),
        billId: billId,
      )..getBill(),
      child: const FinanceBillScreen(),
    );
  }
}

class FinanceBillScreen extends StatelessWidget {
  const FinanceBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceBillCubit>();
    return BlocConsumer<FinanceBillCubit, FinanceBillState>(
      listener: (context, state) {
        if (state is FinanceBillRemindFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is FinanceBillRemindSuccessState) {
          context.showAppMessage(LocaleKeys.financeBillV2RemindedDone.tr());
          cubit.getBill();
        }
      },
      builder: (context, state) {
        final bill = state.bill;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.financeBillV2Title.tr()),
          body: const FinanceBillViewBody(),
          pinned: bill == null || !getCanRemindBill(bill)
              ? null
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.financeBillV2Remind.tr(),
                    icon: AppIcons.bell,
                    isLoading: state is FinanceBillRemindLoadingState,
                    onPressed: cubit.postReminder,
                  ),
                ),
        );
      },
    );
  }
}

class FinanceBillViewBody extends StatelessWidget {
  const FinanceBillViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<FinanceBillCubit, FinanceBillState>(
      builder: (context, state) {
        if (state is FinanceBillFailureState) {
          return AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financeBillV2Title.tr(),
            line: state.message,
          );
        }
        final bill = state.bill;
        if (bill == null) return const AppStatusBody.loading();
        return Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppStatusChip(
                        icon: getBillStatusIcon(bill),
                        label: getBillStatusText(bill)),
                    Gap.h12,
                    AppLtrText(getMoneyText(bill.balancePiastres),
                        style: AppTextStyles.display.tint(palette.text)),
                    Gap.h4,
                    Text(
                      getLocalizedText(
                          arabic: bill.titleAr,
                          english: bill.titleEn,
                          languageCode: languageCode),
                      style: AppTextStyles.body.tint(palette.textSecondary),
                    ),
                  ],
                ),
              ),
              Gap.h12,
              AppSpacedColumn(
                children: [
                  AppListRowCard(
                    icon: AppIcons.hash,
                    title: LocaleKeys.financeBillV2Number.tr(),
                    subtitle: ltrIsolate(bill.number),
                    showsChevron: false,
                  ),
                  if (bill.unitName case final unitName?)
                    AppListRowCard(
                      icon: AppIcons.house,
                      title: LocaleKeys.financeBillV2Unit.tr(),
                      subtitle: unitName,
                      showsChevron: false,
                    ),
                  AppListRowCard(
                    icon: AppIcons.calendar,
                    title: LocaleKeys.financeBillV2Period.tr(),
                    subtitle: getBillPeriodText(bill),
                    showsChevron: false,
                  ),
                  if (bill.dueOn case final dueOn?)
                    AppListRowCard(
                      icon: AppIcons.clock,
                      title: LocaleKeys.financeBillV2DueOn.tr(),
                      subtitle: ltrIsolate(dueOn),
                      showsChevron: false,
                    ),
                  AppListRowCard(
                    icon: AppIcons.wallet,
                    title: LocaleKeys.financeBillV2Amount.tr(),
                    subtitle: getMoneyText(bill.amountPiastres),
                    showsChevron: false,
                  ),
                  if (bill.hasOpenDispute)
                    AppListRowCard(
                      icon: AppIcons.messageSquareWarning,
                      title: LocaleKeys.financeBillV2DisputeOpen.tr(),
                      showsChevron: false,
                    ),
                ],
              ),
              if (bill.lines.isNotEmpty) ...[
                AppSectionHeader(title: LocaleKeys.financeBillV2Lines.tr()),
                AppSpacedColumn(
                  children: [
                    for (final line in bill.lines)
                      AppListRowCard(
                        icon: AppIcons.fileText,
                        title: getLocalizedText(
                            arabic: line.labelAr,
                            english: line.labelEn,
                            languageCode: languageCode),
                        subtitle: getMoneyText(line.amountPiastres),
                        showsChevron: false,
                      ),
                  ],
                ),
              ],
              if (bill.events.isNotEmpty) ...[
                AppSectionHeader(title: LocaleKeys.financeBillV2History.tr()),
                AppSpacedColumn(
                  children: [
                    for (final event in bill.events)
                      AppListRowCard(
                        icon: getBillEventIcon(event.kind),
                        title: getBillEventText(event.kind),
                        subtitle: getDateText(event.at, languageCode),
                        showsChevron: false,
                      ),
                  ],
                ),
              ],
              Gap.h24,
            ],
          ),
        );
      },
    );
  }
}

class FinanceDisputePage extends StatelessWidget {
  const FinanceDisputePage({super.key, required this.disputeId});

  final String disputeId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceDisputeCubit(
        serviceLocator<GetFinanceDisputeDetail>(),
        serviceLocator<OpenFinanceDispute>(),
        serviceLocator<DecideFinanceDispute>(),
        disputeId: disputeId,
      )..getDetail(),
      child: const FinanceDisputeScreen(),
    );
  }
}

class FinanceDisputeScreen extends StatelessWidget {
  const FinanceDisputeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceDisputeCubit>();
    return BlocConsumer<FinanceDisputeCubit, FinanceDisputeState>(
      listener: (context, state) {
        if (state is FinanceDisputeSendFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is FinanceDisputeSendSuccessState) {
          context.showAppMessage(LocaleKeys.financeBackendDisputeSent.tr());
          context.pop(true);
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.financeDisputeTitle.tr()),
          body: const FinanceDisputeViewBody(),
          pinned: detail == null || getIsDisputeAnswered(detail)
              ? null
              : AppPinnedActions(
                  explanation: LocaleKeys.financeDisputeHint.tr(namedArgs: {
                    'name': detail.submitterName ?? detail.unitName ?? '',
                  }),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.financeDisputeSend.tr(),
                    icon: AppIcons.send,
                    isLoading: state is FinanceDisputeSendLoadingState,
                    onPressed: cubit.postDecision,
                  ),
                ),
        );
      },
    );
  }
}

class FinanceDisputeDecisionWidget extends StatelessWidget {
  const FinanceDisputeDecisionWidget({
    super.key,
    required this.selectedDecision,
    required this.balancePiastres,
    required this.amountController,
    required this.noteController,
    required this.onDecisionSelected,
  });

  final String selectedDecision;
  final int balancePiastres;
  final TextEditingController amountController;
  final TextEditingController noteController;
  final ValueChanged<String> onDecisionSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final decision in financeDisputeDecisionCodes) ...[
                if (decision != financeDisputeDecisionCodes.first) Gap.w8,
                Expanded(
                  child: AppFilterChip(
                    label: getDisputeDecisionTitle(decision),
                    icon: getDisputeDecisionIcon(decision),
                    isSelected: decision == selectedDecision,
                    isOnCard: true,
                    onTap: () => onDecisionSelected(decision),
                  ),
                ),
              ],
            ],
          ),
          Gap.h8,
          Text(getDisputeDecisionLine(selectedDecision),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          if (selectedDecision == 'reduce') ...[
            Gap.h16,
            AppTextField(
              label: LocaleKeys.financeDisputeV2NewAmount.tr(),
              hint: LocaleKeys.financeDisputeV2NewAmountHint
                  .tr(namedArgs: {'amount': getMoneyText(balancePiastres)}),
              icon: AppIcons.wallet,
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              isLeftToRight: true,
            ),
          ],
          Gap.h16,
          AppNoteField(
            label: selectedDecision == 'reject'
                ? LocaleKeys.financeDisputeV2Note.tr()
                : LocaleKeys.financeDisputeV2NoteOptional.tr(),
            controller: noteController,
            isOnCard: true,
          ),
        ],
      ),
    );
  }
}

class FinanceDisputeViewBody extends StatelessWidget {
  const FinanceDisputeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<FinanceDisputeCubit, FinanceDisputeState>(
      builder: (context, state) {
        if (state is FinanceDisputeFailureState) {
          return AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financeDisputeTitle.tr(),
            line: state.message,
          );
        }
        final detail = state.detail;
        if (detail == null) return const AppStatusBody.loading();
        final cubit = context.read<FinanceDisputeCubit>();
        return Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(LocaleKeys.financeDisputeV2Bill.tr(),
                        style:
                            AppTextStyles.label.tint(palette.textSecondary)),
                    Gap.h4,
                    AppLtrText(getMoneyText(detail.balancePiastres),
                        style: AppTextStyles.display.tint(palette.text)),
                    Text(
                      [
                        getLocalizedText(
                            arabic: detail.billTitleAr,
                            english: detail.billTitleEn,
                            languageCode: languageCode),
                        detail.unitName,
                        detail.billNumber,
                      ]
                          .whereType<String>()
                          .where((part) => part.isNotEmpty)
                          .join(' · '),
                      style: AppTextStyles.body.tint(palette.textSecondary),
                    ),
                  ],
                ),
              ),
              AppSectionHeader(
                  title: LocaleKeys.financeDisputeV2ResidentWrote.tr()),
              AppListRowCard(
                icon: AppIcons.user,
                title: [detail.submitterName, getDisputeReasonText(detail.reason)]
                    .whereType<String>()
                    .join(' · '),
                subtitle: detail.details,
                showsChevron: false,
              ),
              AppSectionHeader(
                  title: LocaleKeys.financeDisputeV2Attachments.tr()),
              if (detail.attachmentPaths.isEmpty)
                AppListRowCard(
                  icon: AppIcons.paperclip,
                  title: LocaleKeys.financeDisputeV2NoAttachments.tr(),
                  showsChevron: false,
                )
              else
                AppSpacedColumn(
                  children: [
                    for (final path in detail.attachmentPaths)
                      AppStoragePhoto(
                        bucket: StorageFiles.receipts,
                        path: path,
                        semanticLabel:
                            LocaleKeys.financeDisputeV2Attachments.tr(),
                        viewerPaths: detail.attachmentPaths,
                        aspectRatio: 3 / 4,
                      ),
                  ],
                ),
              if (getIsDisputeAnswered(detail)) ...[
                AppSectionHeader(title: LocaleKeys.financeDisputeV2Decision.tr()),
                AppListRowCard(
                  icon: getDisputeDecisionIcon(detail.decision ?? 'reject'),
                  title: getDisputeDecidedText(detail),
                  subtitle: detail.decisionNote,
                  showsChevron: false,
                ),
              ] else ...[
                AppSectionHeader(title: LocaleKeys.financeDisputeV2Decision.tr()),
                FinanceDisputeDecisionWidget(
                  selectedDecision: state.decision,
                  balancePiastres: detail.balancePiastres,
                  amountController: cubit.amountController,
                  noteController: cubit.noteController,
                  onDecisionSelected: cubit.selectDecision,
                ),
              ],
              Gap.h24,
            ],
          ),
        );
      },
    );
  }
}

class FinanceDisputeScreen extends StatelessWidget {
  const FinanceDisputeScreen({super.key, required this.disputeId});

  final String disputeId;

  List<AppChoiceData> get _decisions => [
        AppChoiceData(
          icon: AppIcons.circleX,
          title: LocaleKeys.financeDisputeCancel.tr(),
          line: LocaleKeys.financeDisputeCancelLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.percent,
          title: LocaleKeys.financeDisputeReduce.tr(),
          line: LocaleKeys.financeDisputeReduceLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.ban,
          title: LocaleKeys.financeDisputeReject.tr(),
          line: LocaleKeys.financeDisputeRejectLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final resident = LocaleKeys.financeSampleRamiName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeDisputeTitle.tr()),
      body: FinanceDisputeBody(
        title: LocaleKeys.financeDisputeLateFeeTitle
            .tr(namedArgs: {'amount': formatMoney(200)}),
        residentName: resident,
        residentText: LocaleKeys.financeSampleRamiText.tr(),
        decisions: _decisions,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.financeDisputeHint.tr(namedArgs: {'name': resident}),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeDisputeSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class FinanceDisputesScreen extends StatelessWidget {
  const FinanceDisputesScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.financeDisputesNew.tr(),
        LocaleKeys.financeDisputesAnswered.tr()
      ];

  List<FinanceAmountRowEntity> get _disputes => [
        FinanceAmountRowEntity(
          id: 'flat-6b-late-fee',
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleRami.tr(),
          line: LocaleKeys.financeSampleLateFeeOctober.tr(),
          amount: formatMoney(200),
        ),
        FinanceAmountRowEntity(
          id: 'villa-12-cleaning',
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleWael.tr(),
          line: LocaleKeys.financeSampleDuplicateCleaning.tr(),
          amount: formatMoney(350),
        ),
        FinanceAmountRowEntity(
          id: 'flat-3b-water',
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleNoha.tr(),
          line: LocaleKeys.financeSampleAugustWater.tr(),
          amount: formatMoney(620),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeMoreDisputes.tr()),
      body: FinanceAmountListBodyWidget(
        filters: _filters,
        rows: _disputes,
        onRowPressed: (dispute) =>
            context.push(FinanceRoutes.dispute(dispute.id)),
      ),
    );
  }
}

class FinanceHomeScreen extends StatelessWidget {
  const FinanceHomeScreen({super.key});

  List<FinanceDecisionEntity> get _decisions => [
        FinanceDecisionEntity(
          id: 'delta-hall',
          kind: FinanceDecisionKind.refund,
          icon: AppIcons.undo2,
          title: LocaleKeys.financeSampleRefundTitle
              .tr(namedArgs: {'amount': formatMoney(1500)}),
          line: LocaleKeys.financeSampleRefundLine.tr(),
        ),
        FinanceDecisionEntity(
          id: 'flat-6b-late-fee',
          kind: FinanceDecisionKind.dispute,
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleDisputeTitle
              .tr(namedArgs: {'amount': formatMoney(200)}),
          line: LocaleKeys.financeSampleDisputeLine.tr(),
        ),
        FinanceDecisionEntity(
          id: 'youssef-nabil',
          kind: FinanceDecisionKind.registration,
          icon: AppIcons.badgeCheck,
          title: LocaleKeys.financeSampleRegistrationTitle.tr(),
          line: LocaleKeys.financeSampleRegistrationLine.tr(),
        ),
      ];

  void _open(BuildContext context, FinanceDecisionEntity decision) {
    switch (decision.kind) {
      case FinanceDecisionKind.refund:
        context.push(FinanceRoutes.homeRefund(decision.id));
      case FinanceDecisionKind.dispute:
        context.push(FinanceRoutes.homeDispute(decision.id));
      case FinanceDecisionKind.registration:
        context.push(FinanceRoutes.registration(decision.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: FinanceHomeBody(
        staffName: LocaleKeys.rolesFinanceStaff.tr(),
        roleLine: LocaleKeys.rolesFinanceTitle.tr(),
        collectionRate: ltrIsolate('77%'),
        overdueUnits: 31,
        decisions: _decisions,
        onOverduePressed: () => context.go(FinanceRoutes.invoices),
        onDecisionPressed: (decision) => _open(context, decision),
        onIssuePressed: () => context.push(FinanceRoutes.issue),
      ),
    );
  }
}

class FinanceInvoiceScreen extends StatelessWidget {
  const FinanceInvoiceScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    final owner = LocaleKeys.financeSampleSamehName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeInvoiceTitle.tr()),
      body: FinanceSummaryBodyWidget(
        statusIcon: AppIcons.clockAlert,
        statusLabel: LocaleKeys.financeSampleLateDays.tr(),
        amount: formatMoney(4800),
        line: LocaleKeys.financeSampleOctoberFees.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.financeInvoiceUnit.tr(),
            value: LocaleKeys.financeSampleVilla18.tr(),
          ),
          AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.financeInvoiceOwner.tr(),
              value: owner),
          AppInfoLineData(
              icon: AppIcons.hash,
              label: LocaleKeys.financeInvoiceNumber.tr(),
              value: ltrIsolate('INV-10482')),
          AppInfoLineData(
            icon: AppIcons.bell,
            label: LocaleKeys.financeInvoiceLastReminder.tr(),
            value: LocaleKeys.financeSampleFiveDaysAgo.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.financeInvoiceHint.tr(namedArgs: {'name': owner}),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeInvoiceSendReminder.tr(),
          icon: AppIcons.bellRing,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class FinanceInvoicesScreen extends StatelessWidget {
  const FinanceInvoicesScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.financeInvoicesDue.tr(),
        LocaleKeys.financeInvoicesOverdue.tr(),
        LocaleKeys.financeInvoicesPaid.tr(),
      ];

  List<FinanceAmountRowEntity> get _invoices => [
        FinanceAmountRowEntity(
          id: 'inv-10482',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleSameh.tr(),
          line: LocaleKeys.financeSampleSamehLine.tr(),
          amount: formatMoney(4800),
        ),
        FinanceAmountRowEntity(
          id: 'inv-10377',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleRami.tr(),
          line: LocaleKeys.financeSampleRamiLine.tr(),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'inv-10211',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleLaila.tr(),
          line: LocaleKeys.financeSampleLailaLine.tr(),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'inv-10519',
          icon: AppIcons.fileText,
          title: LocaleKeys.financeSampleTarek.tr(),
          line: LocaleKeys.financeSampleTarekLine.tr(),
          amount: formatMoney(4800),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FinanceAmountListBodyWidget(
        title: LocaleKeys.financeInvoicesTitle.tr(),
        subtitle: LocaleKeys.financeInvoicesSubtitle.tr(),
        filters: _filters,
        initialFilterIndex: 1,
        rows: _invoices,
        onRowPressed: (invoice) =>
            context.push(FinanceRoutes.invoice(invoice.id)),
      ),
    );
  }
}

class FinanceIssuePage extends StatelessWidget {
  const FinanceIssuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceIssueCubit(
        serviceLocator<GetFinanceUnitTargetsUseCase>(),
        serviceLocator<PreviewFinanceInvoiceRun>(),
        serviceLocator<IssueFinanceInvoiceRun>(),
        today: DateUtils.dateOnly(DateTime.now()),
      )..getTargets(),
      child: const FinanceIssueScreen(),
    );
  }
}

class FinanceIssueScreen extends StatelessWidget {
  const FinanceIssueScreen({super.key});

  Future<void> _confirmIssue(BuildContext context, int count) async {
    final cubit = context.read<FinanceIssueCubit>();
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.filePlus,
      title: LocaleKeys.financeIssueConfirmTitle
          .tr(namedArgs: {'count': ltrIsolate('$count')}),
      message: LocaleKeys.financeIssueConfirmLine.tr(),
      confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
      confirmIcon: AppIcons.check,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed) cubit.postIssue();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FinanceIssueCubit, FinanceIssueState>(
      listener: (context, state) {
        if (state is FinanceIssueFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is FinanceIssueIssueSuccessState) {
          context.showAppMessage(LocaleKeys.financeBackendInvoicesIssued.tr());
          context.go(FinanceRoutes.invoices);
        }
      },
      builder: (context, state) {
        final count = state.form.preview?.count ?? 0;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.financeHomeIssueInvoices.tr()),
          body: const FinanceIssueViewBody(),
          pinned: AppPinnedActions(
            primary: AppPrimaryButton(
              label: LocaleKeys.financeIssueIssueCount
                  .tr(namedArgs: {'count': ltrIsolate('$count')}),
              icon: AppIcons.filePlus,
              isLoading: state is FinanceIssueIssueLoadingState,
              onPressed: count == 0 || state.form.isPreviewLoading
                  ? null
                  : () => _confirmIssue(context, count),
            ),
          ),
        );
      },
    );
  }
}

class FinanceIssueChipsRowWidget extends StatelessWidget {
  const FinanceIssueChipsRowWidget({
    super.key,
    required this.codes,
    required this.selectedCode,
    required this.labelOf,
    required this.onSelected,
    this.iconOf,
  });

  final List<String> codes;
  final String selectedCode;
  final String Function(String code) labelOf;
  final IconData Function(String code)? iconOf;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final code in codes) ...[
          if (code != codes.first) Gap.w8,
          Expanded(
            child: AppFilterChip(
              label: labelOf(code),
              icon: iconOf?.call(code),
              isSelected: code == selectedCode,
              isOnCard: true,
              onTap: () => onSelected(code),
            ),
          ),
        ],
      ],
    );
  }
}

class FinanceIssueSummaryWidget extends StatelessWidget {
  const FinanceIssueSummaryWidget({super.key, required this.form});

  final FinanceIssueFormEntity form;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final preview = form.preview;
    final secondary = AppTextStyles.secondary.tint(palette.textSecondary);
    final notes = <String>[
      if (!form.isAllOwners && form.unitIds.isEmpty)
        LocaleKeys.financeIssueV2PickUnitsFirst.tr(),
      if (form.isPreviewLoading) LocaleKeys.financeIssueV2Loading.tr(),
      if (preview != null && preview.count == 0)
        LocaleKeys.financeIssueV2NothingToIssue.tr(),
      if (preview != null && preview.alreadyBilled > 0)
        LocaleKeys.financeIssueV2AlreadyBilled
            .tr(namedArgs: {'count': ltrIsolate('${preview.alreadyBilled}')}),
      if (preview != null && preview.skipped > 0)
        LocaleKeys.financeIssueV2NoRateFor
            .tr(namedArgs: {'count': ltrIsolate('${preview.skipped}')}),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppLtrText('${preview?.count ?? 0}',
                  style: AppTextStyles.bigNumber.tint(palette.text)),
              Gap.w8,
              Text(LocaleKeys.financeIssueToIssue.tr(),
                  style: AppTextStyles.body.tint(palette.textSecondary)),
            ],
          ),
          Row(
            children: [
              AppLtrText(
                  formatThousands(((preview?.totalPiastres ?? 0) / 100).round()),
                  style: AppTextStyles.bigNumber.tint(palette.text)),
              Gap.w8,
              Text(LocaleKeys.financeIssueTotal.tr(),
                  style: AppTextStyles.body.tint(palette.textSecondary)),
            ],
          ),
          for (final note in notes) ...[
            Gap.h4,
            Text(note, style: secondary),
          ],
        ],
      ),
    );
  }
}

class FinanceIssueUnitsWidget extends StatelessWidget {
  const FinanceIssueUnitsWidget({
    super.key,
    required this.form,
    required this.searchController,
    required this.onBuildingSelected,
    required this.onUnitPressed,
  });

  final FinanceIssueFormEntity form;
  final TextEditingController searchController;
  final ValueChanged<int> onBuildingSelected;
  final ValueChanged<int> onUnitPressed;

  @override
  Widget build(BuildContext context) {
    final building = getBuildingOf(form.buildings, form.buildingId);
    final isSearching = form.query.trim().isNotEmpty;
    final matches = getMatchingUnits(form.buildings, form.query);
    final languageCode = context.locale.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          icon: AppIcons.search,
          hint: LocaleKeys.financeIssueV2SearchUnits.tr(),
          controller: searchController,
          isOnPage: true,
        ),
        Gap.h12,
        AppChipScrollRow(
          children: [
            for (final item in form.buildings)
              AppFilterChip(
                label: getBuildingName(item.number),
                isSelected: !isSearching && item.id == form.buildingId,
                onTap: () => onBuildingSelected(item.id),
              ),
          ],
        ),
        Gap.h12,
        AppListRowCard(
          icon: AppIcons.building,
          title: isSearching || building == null
              ? LocaleKeys.financeIssueV2PickBuilding.tr()
              : '${getBuildingName(building.number)} · '
                  '${getBuildingZoneText(building, languageCode)}',
          subtitle: getChosenUnitsText(form.unitIds.length),
          showsChevron: false,
        ),
        Gap.h12,
        if (isSearching && matches.isEmpty)
          AppListRowCard(
            icon: AppIcons.search,
            title: LocaleKeys.financeIssueV2NoUnits.tr(),
            showsChevron: false,
          )
        else if (isSearching)
          AppSpacedColumn(
            children: [
              for (final (unit, unitBuilding) in matches)
                AppSelectionCard(
                  icon: AppIcons.house,
                  title: unit.name,
                  subtitle: [unit.ownerName, getBuildingName(unitBuilding.number)]
                      .whereType<String>()
                      .join(' · '),
                  isSelected: form.unitIds.contains(unit.id),
                  onTap: () => onUnitPressed(unit.id),
                ),
            ],
          )
        else if (building != null)
          AppSpacedColumn(
            children: [
              for (final unit in building.units)
                AppSelectionCard(
                  icon: AppIcons.house,
                  title: unit.name,
                  subtitle: unit.ownerName,
                  isSelected: form.unitIds.contains(unit.id),
                  onTap: () => onUnitPressed(unit.id),
                ),
            ],
          ),
      ],
    );
  }
}

class FinanceIssueViewBody extends StatelessWidget {
  const FinanceIssueViewBody({super.key});

  Future<void> _pickDueOn(BuildContext context) async {
    final cubit = context.read<FinanceIssueCubit>();
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.form.dueOn,
      firstDate: today,
      lastDate: today.add(const Duration(days: 400)),
    );
    if (picked != null) cubit.putDueOn(picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceIssueCubit>();
    final palette = context.palette;
    return BlocBuilder<FinanceIssueCubit, FinanceIssueState>(
      builder: (context, state) {
        final form = state.form;
        return Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FinanceIssueChipsRowWidget(
                      codes: financeIssuePeriodCodes,
                      selectedCode: form.period,
                      labelOf: getPeriodText,
                      onSelected: cubit.selectPeriod,
                    ),
                    Gap.h16,
                    Text(LocaleKeys.financeIssueV2FeeType.tr(),
                        style:
                            AppTextStyles.label.tint(palette.textSecondary)),
                    Gap.h8,
                    FinanceIssueChipsRowWidget(
                      codes: financeIssueFeeTypeCodes,
                      selectedCode: form.feeType,
                      labelOf: getFeeTypeText,
                      iconOf: getFeeTypeIcon,
                      onSelected: cubit.selectFeeType,
                    ),
                  ],
                ),
              ),
              Gap.h12,
              AppListRowCard(
                icon: AppIcons.calendar,
                title: LocaleKeys.financeIssueV2DueDate.tr(),
                subtitle:
                    '${ltrIsolate(getIsoDate(form.dueOn))} · ${LocaleKeys.financeIssueV2PeriodLine.tr(namedArgs: {
                      'date': ltrIsolate(getIsoDate(getPeriodStart(
                          period: form.period, dueOn: form.dueOn))),
                    })}',
                onTap: () => _pickDueOn(context),
              ),
              AppSectionHeader(title: LocaleKeys.financeIssueV2Units.tr()),
              Row(
                children: [
                  Expanded(
                    child: AppFilterChip(
                      label: LocaleKeys.financeIssueV2AllOwners.tr(),
                      icon: AppIcons.users,
                      isSelected: form.isAllOwners,
                      onTap: () => cubit.selectAllOwners(true),
                    ),
                  ),
                  Gap.w8,
                  Expanded(
                    child: AppFilterChip(
                      label: LocaleKeys.financeIssueV2ChosenUnits.tr(),
                      icon: AppIcons.house,
                      isSelected: !form.isAllOwners,
                      onTap: () => cubit.selectAllOwners(false),
                    ),
                  ),
                ],
              ),
              if (!form.isAllOwners) ...[
                Gap.h12,
                FinanceIssueUnitsWidget(
                  form: form,
                  searchController: cubit.searchController,
                  onBuildingSelected: cubit.selectBuilding,
                  onUnitPressed: cubit.toggleUnit,
                ),
              ],
              Gap.h12,
              FinanceIssueSummaryWidget(form: form),
              Gap.h24,
            ],
          ),
        );
      },
    );
  }
}

class FinanceIssueScreen extends StatelessWidget {
  const FinanceIssueScreen({super.key});

  static const int _count = 312;

  List<String> get _periods => [
        LocaleKeys.financeIssueMonthly.tr(),
        LocaleKeys.financeIssueQuarterly.tr(),
        LocaleKeys.financeIssueYearly.tr(),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.filePlus,
      title: LocaleKeys.financeIssueConfirmTitle
          .tr(namedArgs: {'count': '$_count'}),
      message: LocaleKeys.financeIssueConfirmLine.tr(),
      confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
      confirmIcon: AppIcons.check,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) context.go(FinanceRoutes.invoices);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeHomeIssueInvoices.tr()),
      body: FinanceIssueBody(
        periods: _periods,
        feeType: LocaleKeys.financeIssueMaintenanceFees.tr(),
        units: LocaleKeys.financeIssueAllUnits.tr(),
        dueDate: LocaleKeys.financeSampleDec1.tr(),
        facts: [
          AppFactData(
              number: ltrIsolate('$_count'),
              words: LocaleKeys.financeIssueToIssue.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(1497600)),
              words: LocaleKeys.financeIssueTotal.tr()),
        ],
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
            label: LocaleKeys.financeIssuePreview.tr(),
            icon: AppIcons.eye,
            onPressed: () {}),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeIssueIssueCount
              .tr(namedArgs: {'count': '$_count'}),
          icon: AppIcons.filePlus,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}

class FinanceMoreScreen extends StatelessWidget {
  const FinanceMoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: LocaleKeys.commonSignOutTitle.tr(),
      message: LocaleKeys.commonSignOutLine.tr(),
      confirmLabel: LocaleKeys.commonSignOut.tr(),
      confirmIcon: AppIcons.logOut,
    );
    if (isConfirmed && context.mounted) {
      await StaffEntryNavigation.signOutAndLeave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: FinanceMoreBody(
        newDisputes: 3,
        overdueUnits: 31,
        onDisputesPressed: () => context.push(FinanceRoutes.disputes),
        onOverduePressed: () => context.push(FinanceRoutes.overdue),
        onReportsPressed: () => context.push(FinanceRoutes.reports),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}

class FinanceOverdueScreen extends StatelessWidget {
  const FinanceOverdueScreen({super.key});

  List<String> get _ranges => [
        LocaleKeys.financeOverdueUnder30.tr(),
        LocaleKeys.financeOverdueFrom30to90.tr(),
        LocaleKeys.financeOverdueOver90.tr(),
      ];

  String _line(num amount, int days) => LocaleKeys.financeOverdueLine.tr(
      namedArgs: {'amount': formatMoney(amount), 'days': ltrIsolate('$days')});

  List<FinanceOverdueOwnerEntity> get _owners => [
        FinanceOverdueOwnerEntity(
          id: 'flat-2c',
          letter: LocaleKeys.financeSampleLailaLetter.tr(),
          title: LocaleKeys.financeSampleLaila.tr(),
          line: _line(1800, 45),
        ),
        FinanceOverdueOwnerEntity(
          id: 'flat-6b',
          letter: LocaleKeys.financeSampleRamiLetter.tr(),
          title: LocaleKeys.financeSampleRami.tr(),
          line: _line(1800, 32),
        ),
        FinanceOverdueOwnerEntity(
          id: 'villa-9',
          letter: LocaleKeys.financeSampleKamalLetter.tr(),
          title: LocaleKeys.financeSampleKamal.tr(),
          line: _line(9600, 61),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeMoreOverdue.tr()),
      body: FinanceOverdueBody(
        ranges: _ranges,
        facts: [
          AppFactData(
              number: ltrIsolate('31'),
              words: LocaleKeys.financeOverdueUnits.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(186400)),
              words: LocaleKeys.financeOverdueTotal.tr()),
        ],
        owners: _owners,
        onRemindPressed: (_) {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.financeOverdueHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeOverdueRemindAll.tr(),
          icon: AppIcons.bellRing,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class FinancePaymentPage extends StatelessWidget {
  const FinancePaymentPage({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinancePaymentCubit(
        serviceLocator<GetFinancePaymentDetailUseCase>(),
        paymentId: paymentId,
      )..getPayment(),
      child: const FinancePaymentScreen(),
    );
  }
}

class FinancePaymentScreen extends StatelessWidget {
  const FinancePaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financePaymentV2Title.tr()),
      body: const FinancePaymentViewBody(),
    );
  }
}

class FinancePaymentViewBody extends StatelessWidget {
  const FinancePaymentViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<FinancePaymentCubit, FinancePaymentState>(
      builder: (context, state) => switch (state) {
        FinancePaymentInitialState() || FinancePaymentLoadingState() =>
          const AppStatusBody.loading(),
        FinancePaymentFailureState(:final message) => AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financePaymentV2Title.tr(),
            line: message,
          ),
        FinancePaymentSuccessState(:final payment) => Padding(
            padding: AppSpace.screenHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppStatusChip(
                        icon: getPaymentStatusIcon(payment.status),
                        label: getPaymentStatusText(payment.status),
                      ),
                      Gap.h12,
                      AppLtrText(getMoneyText(payment.totalPiastres),
                          style: AppTextStyles.display.tint(palette.text)),
                      Gap.h4,
                      Text(
                        [payment.payerName, payment.unitName]
                            .whereType<String>()
                            .join(' · '),
                        style:
                            AppTextStyles.body.tint(palette.textSecondary),
                      ),
                    ],
                  ),
                ),
                Gap.h12,
                AppSpacedColumn(
                  children: [
                    if (payment.receiptNumber case final receipt?)
                      AppListRowCard(
                        icon: AppIcons.receipt,
                        title: LocaleKeys.financePaymentV2Receipt.tr(),
                        subtitle: ltrIsolate(receipt),
                        showsChevron: false,
                      ),
                    AppListRowCard(
                      icon: AppIcons.creditCard,
                      title: LocaleKeys.financePaymentV2Method.tr(),
                      subtitle: [
                        getPaymentMethodText(payment.method),
                        getPaymentPurposeText(payment.purpose),
                      ].where((part) => part.isNotEmpty).join(' · '),
                      showsChevron: false,
                    ),
                    AppListRowCard(
                      icon: AppIcons.clock,
                      title: LocaleKeys.financePaymentV2At.tr(),
                      subtitle: getDateText(
                          payment.succeededAt ?? payment.createdAt,
                          languageCode),
                      showsChevron: false,
                    ),
                    AppListRowCard(
                      icon: AppIcons.wallet,
                      title: LocaleKeys.financePaymentV2Amount.tr(),
                      subtitle: [
                        getMoneyText(payment.amountPiastres),
                        if (payment.feePiastres > 0)
                          '${LocaleKeys.financePaymentV2Fee.tr()} '
                              '${getMoneyText(payment.feePiastres)}',
                      ].join(' · '),
                      showsChevron: false,
                    ),
                  ],
                ),
                if (payment.bills.isNotEmpty) ...[
                  AppSectionHeader(
                      title: LocaleKeys.financePaymentV2Bills.tr()),
                  AppSpacedColumn(
                    children: [
                      for (final bill in payment.bills)
                        AppListRowCard(
                          icon: AppIcons.fileText,
                          title: getPaidBillTitle(bill, languageCode),
                          subtitle:
                              '${ltrIsolate(bill.number)} · '
                              '${getMoneyText(bill.amountPiastres)}',
                          showsChevron: false,
                        ),
                    ],
                  ),
                ],
                Gap.h24,
              ],
            ),
          ),
      },
    );
  }
}

class FinancePaymentScreen extends StatelessWidget {
  const FinancePaymentScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financePaymentTitle.tr()),
      body: FinanceSummaryBodyWidget(
        statusIcon: AppIcons.circleCheck,
        statusLabel: LocaleKeys.financePaymentSucceeded.tr(),
        amount: formatMoney(4800),
        line: LocaleKeys.financeSampleOctoberFees.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.financePaymentResident.tr(),
            value: LocaleKeys.financeSampleOmar.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.creditCard,
            label: LocaleKeys.financePaymentMethod.tr(),
            value: LocaleKeys.financePaymentCardEnding.tr(
              namedArgs: {'digits': ltrIsolate('4821')},
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.financePaymentTime.tr(),
            value: LocaleKeys.financePaymentTodayAt.tr(
              namedArgs: {'time': formatClock('10:42')},
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.hash,
            label: LocaleKeys.financePaymentReference.tr(),
            value: ltrIsolate('PAY-77812'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.financePaymentHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.financePaymentSendReceipt.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class FinancePaymentsScreen extends StatelessWidget {
  const FinancePaymentsScreen({super.key});

  List<String> get _filters =>
      [LocaleKeys.commonToday.tr(), LocaleKeys.financePaymentsWeek.tr()];

  List<FinanceAmountRowEntity> get _payments => [
        FinanceAmountRowEntity(
          id: 'pay-77812',
          icon: AppIcons.creditCard,
          title: LocaleKeys.financeSampleOmar.tr(),
          line: LocaleKeys.financeSampleBankCardAt
              .tr(namedArgs: {'time': formatClock('10:42')}),
          amount: formatMoney(4800),
        ),
        FinanceAmountRowEntity(
          id: 'pay-77809',
          icon: AppIcons.smartphone,
          title: LocaleKeys.financeSampleMona.tr(),
          line: LocaleKeys.financeSampleWalletAt
              .tr(namedArgs: {'time': formatClock('09:15')}),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'pay-77801',
          icon: AppIcons.creditCard,
          title: LocaleKeys.financeSampleSara.tr(),
          line: LocaleKeys.financeSampleBankCardAt
              .tr(namedArgs: {'time': formatClock('08:30')}),
          amount: formatMoney(1800),
        ),
        FinanceAmountRowEntity(
          id: 'pay-77798',
          icon: AppIcons.smartphone,
          title: LocaleKeys.financeSampleHala.tr(),
          line: LocaleKeys.financeSamplePadelAt
              .tr(namedArgs: {'time': formatClock('08:05')}),
          amount: formatMoney(300),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FinanceAmountListBodyWidget(
        title: LocaleKeys.financePaymentsTitle.tr(),
        subtitle: LocaleKeys.financePaymentsSubtitle.tr(),
        filters: _filters,
        rows: _payments,
        onRowPressed: (row) => context.push(FinanceRoutes.payment(row.id)),
      ),
    );
  }
}

class FinanceRefundScreen extends StatelessWidget {
  const FinanceRefundScreen({super.key, required this.refundId});

  final String refundId;

  Future<void> _accept(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.undo2,
      title: LocaleKeys.financeRefundConfirmTitle.tr(),
      message: LocaleKeys.financeRefundConfirmLine.tr(),
      confirmLabel: LocaleKeys.financeRefundConfirm.tr(),
      confirmIcon: AppIcons.undo2,
    );
    if (isConfirmed && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeRefundTitle.tr()),
      body: FinanceSummaryBodyWidget(
        statusIcon: AppIcons.clockAlert,
        statusLabel: LocaleKeys.financeRefundAwaitingYou.tr(),
        amount: formatMoney(1500),
        line: LocaleKeys.financeSampleHallNov2.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.financeRefundBooking.tr(),
            value: LocaleKeys.financeSampleDelta.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.financeRefundCancellation.tr(),
            value: LocaleKeys.financeSampleThreeHoursBefore.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.messageSquareWarning,
            label: LocaleKeys.financeRefundReason.tr(),
            value: LocaleKeys.financeSamplePostponed.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.financeRefundHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.financeRefundRejectWithReason.tr(),
          icon: AppIcons.ban,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeRefundAccept.tr(),
          icon: AppIcons.circleCheck,
          onPressed: () => _accept(context),
        ),
      ),
    );
  }
}

class FinanceRefundsScreen extends StatelessWidget {
  const FinanceRefundsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.financeRefundsPending.tr(),
        LocaleKeys.financeRefundsAutomatic.tr(),
        LocaleKeys.financeRefundsRejected.tr(),
      ];

  List<FinanceAmountRowEntity> get _refunds => [
        FinanceAmountRowEntity(
          id: 'delta-hall',
          icon: AppIcons.undo2,
          title: LocaleKeys.financeSampleDelta.tr(),
          line: LocaleKeys.financeSampleDeltaLine.tr(),
          amount: formatMoney(1500),
        ),
        FinanceAmountRowEntity(
          id: 'hala-padel',
          icon: AppIcons.undo2,
          title: LocaleKeys.financeSampleHala.tr(),
          line: LocaleKeys.financeSampleHalaLine.tr(),
          amount: formatMoney(300),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FinanceAmountListBodyWidget(
        title: LocaleKeys.financeRefundsTitle.tr(),
        subtitle: LocaleKeys.financeRefundsSubtitle.tr(),
        filters: _filters,
        rows: _refunds,
        onRowPressed: (row) => context.push(FinanceRoutes.refund(row.id)),
      ),
    );
  }
}

class FinanceRegistrationScreen extends StatelessWidget {
  const FinanceRegistrationScreen({super.key, required this.registrationId});

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    final name = LocaleKeys.financeSampleYoussefName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeRegistrationTitle.tr()),
      body: FinanceRegistrationBody(
        letter: LocaleKeys.financeSampleYoussefLetter.tr(),
        name: name,
        line: LocaleKeys.financeRegistrationOwnerOf
            .tr(namedArgs: {'unit': LocaleKeys.financeSampleVilla31.tr()}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.keyRound,
            label: LocaleKeys.financeRegistrationUnitStatus.tr(),
            value: LocaleKeys.financeRegistrationNotHandedOver.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendarCheck,
            label: LocaleKeys.financeRegistrationInstallments.tr(),
            value: LocaleKeys.financeRegistrationPaidUntil.tr(namedArgs: {
              'month': LocaleKeys.financeSampleOctoberMonth.tr()
            }),
          ),
          AppInfoLineData(
            icon: AppIcons.wallet,
            label: LocaleKeys.financeRegistrationMaintenanceDues.tr(),
            value: LocaleKeys.financeRegistrationNone.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.financeRegistrationHint.tr(namedArgs: {'name': name}),
        secondary: AppSecondaryButton(
          label: LocaleKeys.financeRegistrationSuspend.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeRegistrationConfirm.tr(),
          icon: AppIcons.badgeCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class FinanceRegistrationsPage extends StatelessWidget {
  const FinanceRegistrationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FinanceRegistrationsCubit(
          serviceLocator<GetFinanceRegistrationsUseCase>())
        ..getRegistrations(),
      child: const FinanceRegistrationsScreen(),
    );
  }
}

class FinanceRegistrationsScreen extends StatelessWidget {
  const FinanceRegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow:
          AppBackRow(title: LocaleKeys.financeRegistrationsTitle.tr()),
      body: const FinanceRegistrationsViewBody(),
    );
  }
}

class FinanceRegistrationsViewBody extends StatelessWidget {
  const FinanceRegistrationsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceRegistrationsCubit>();
    return BlocBuilder<FinanceRegistrationsCubit, FinanceRegistrationsState>(
      builder: (context, state) => switch (state) {
        FinanceRegistrationsInitialState() ||
        FinanceRegistrationsLoadingState() =>
          const AppStatusBody.loading(),
        FinanceRegistrationsEmptyState() => AppStatusBody.message(
            icon: AppIcons.userPlus,
            title: LocaleKeys.financeRegistrationsEmpty.tr(),
            line: LocaleKeys.financeRegistrationsSubtitle.tr(),
          ),
        FinanceRegistrationsFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financeRegistrationsTitle.tr(),
            line: message,
          ),
        FinanceRegistrationsSuccessState(:final rows) => Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSpacedColumn(
              children: [
                for (final row in rows)
                  AppListRowCard(
                    icon: AppIcons.userPlus,
                    title: row.profileName ?? row.unitName ?? '',
                    subtitle: [
                      row.unitName,
                      getRelationshipText(row.relationship),
                      getRegistrationDuesText(row.openDuesPiastres),
                    ].whereType<String>().join(' · '),
                    onTap: () async {
                      await context.push(
                          FinanceRoutes.registration(row.registrationId));
                      await cubit.getRegistrations();
                    },
                  ),
              ],
            ),
          ),
      },
    );
  }
}

class FinanceReportsScreen extends StatelessWidget {
  const FinanceReportsScreen({super.key});

  List<String> get _periods => [
        LocaleKeys.financeReportsMonths6.tr(),
        LocaleKeys.financeReportsYear.tr(),
        LocaleKeys.financeReportsAllTime.tr(),
      ];

  List<AppBarChartBarData> get _bars => [
        AppBarChartBarData(
            label: LocaleKeys.financeReportsMay.tr(), value: 1080),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsJune.tr(), value: 1120),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsJuly.tr(), value: 1050),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsAugust.tr(), value: 1140),
        AppBarChartBarData(
            label: LocaleKeys.financeReportsSeptember.tr(), value: 1170),
        AppBarChartBarData(
          label: LocaleKeys.financeReportsOctober.tr(),
          value: 1240,
          peakLabel: LocaleKeys.financeReportsMillion
              .tr(namedArgs: {'value': ltrIsolate('1.24')}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeMoreReports.tr()),
      body: FinanceReportsBody(
        periods: _periods,
        bars: _bars,
        facts: [
          AppFactData(
              number: ltrIsolate(formatThousands(1240000)),
              words: LocaleKeys.financeReportsCollectedOctober.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(186400)),
              words: LocaleKeys.financeReportsOverdue.tr()),
          AppFactData(
              number: ltrIsolate(formatThousands(12300)),
              words: LocaleKeys.financeReportsRefunded.tr()),
        ],
      ),
    );
  }
}

class StaffFinanceDisputesScreen extends StatelessWidget {
  const StaffFinanceDisputesScreen({super.key});

  static const List<String> _statuses = ['new', 'answered'];

  static String _reasonLabel(String? code) => switch (code) {
        'amount_wrong' => LocaleKeys.financeBackendReasonAmountWrong.tr(),
        'already_paid' => LocaleKeys.financeBackendReasonAlreadyPaid.tr(),
        'not_my_unit' => LocaleKeys.financeBackendReasonNotMyUnit.tr(),
        'service_not_provided' =>
          LocaleKeys.financeBackendReasonServiceNotProvided.tr(),
        _ => LocaleKeys.financeBackendReasonOther.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeMoreDisputes.tr());
    return AppLoadView<List<List<FinanceDisputeRowEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final status in _statuses)
            serviceLocator<GetFinanceDisputes>()(
              GetFinanceDisputesParams(compoundId: compoundId, status: status),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final rows = lists[filterIndex];
            final labels = [
              LocaleKeys.financeDisputesNew.tr(),
              LocaleKeys.financeDisputesAnswered.tr(),
            ];
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FinanceAmountListBodyWidget(
                    filters: [
                      for (var i = 0; i < labels.length; i++)
                        '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    onRowPressed: (row) async {
                      await context.push(FinanceRoutes.dispute(row.id));
                      await reload();
                    },
                    rows: [
                      for (final row in rows)
                        FinanceAmountRowEntity(
                          id: row.disputeId,
                          icon: AppIcons.messageSquareWarning,
                          title: [row.unitName, row.submitterName]
                              .whereType<String>()
                              .join(' · '),
                          line: [row.billNumber, _reasonLabel(row.reason)]
                              .whereType<String>()
                              .join(' · '),
                          amount: formatMoney(row.balancePiastres / 100),
                        ),
                    ],
                  ),
                  if (rows.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.messageSquareWarning,
                      title: LocaleKeys.financeBackendNone.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffFinanceDisputeScreen extends StatefulWidget {
  const StaffFinanceDisputeScreen({super.key, required this.disputeId});

  final String disputeId;

  @override
  State<StaffFinanceDisputeScreen> createState() =>
      _StaffFinanceDisputeScreenState();
}

class _StaffFinanceDisputeScreenState extends State<StaffFinanceDisputeScreen> {
  static const List<String> _decisionCodes = ['cancel', 'reduce', 'reject'];

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  int _decisionIndex = 0;
  bool _openedCalled = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _markOpenedIfNeeded(FinanceDisputeDetailEntity detail) {
    if (_openedCalled || detail.status != 'new') return;
    _openedCalled = true;
    unawaited(serviceLocator<OpenFinanceDispute>()(widget.disputeId));
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeDisputeTitle.tr());
    return AppLoadView<FinanceDisputeDetailEntity>(
      load: () => serviceLocator<GetFinanceDisputeDetail>()(widget.disputeId),
      backRow: backRow,
      builder: (context, detail, reload) {
        _markOpenedIfNeeded(detail);
        final resident = detail.submitterName ?? detail.unitName ?? '';
        final isArabic = context.locale.languageCode == 'ar';
        final billTitle = isArabic
            ? (detail.billTitleAr ?? detail.billTitleEn ?? detail.billNumber)
            : (detail.billTitleEn ?? detail.billTitleAr ?? detail.billNumber);
        final amountText = formatMoney(detail.balancePiastres / 100);
        final headerTitle =
            [billTitle, amountText].whereType<String>().join(' · ');
        final residentText =
            [
          StaffFinanceDisputesScreen._reasonLabel(detail.reason),
          detail.details,
        ].whereType<String>().join('\n');
        final isAnswered = detail.decision != null ||
            detail.status == 'answered' ||
            detail.status == 'decided';
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FinanceDisputeBody(
              title: headerTitle,
              residentName: resident,
              residentText: residentText,
              initialDecisionIndex: _decisionIndex,
              onDecisionSelected: (index) =>
                  setState(() => _decisionIndex = index),
              newAmountController:
                  !isAnswered && _decisionIndex == 1 ? _amountController : null,
              newAmountLabel: LocaleKeys.financeBackendNewAmountLabel.tr(),
              noteController: !isAnswered ? _noteController : null,
              noteLabel: LocaleKeys.financeBackendNoteLabel.tr(),
              decisions: [
                AppChoiceData(
                  icon: AppIcons.circleX,
                  title: LocaleKeys.financeDisputeCancel.tr(),
                  line: LocaleKeys.financeDisputeCancelLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.percent,
                  title: LocaleKeys.financeDisputeReduce.tr(),
                  line: LocaleKeys.financeDisputeReduceLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.ban,
                  title: LocaleKeys.financeDisputeReject.tr(),
                  line: LocaleKeys.financeDisputeRejectLine.tr(),
                ),
              ],
            ),
            pinned: isAnswered
                ? null
                : AppPinnedActions(
                    explanation: LocaleKeys.financeDisputeHint
                        .tr(namedArgs: {'name': resident}),
                    primary: AppPrimaryButton(
                      label: LocaleKeys.financeDisputeSend.tr(),
                      icon: AppIcons.send,
                      isLoading: isBusy,
                      onPressed: () {
                        final decision = _decisionCodes[_decisionIndex];
                        int? newAmountPiastres;
                        if (decision == 'reduce') {
                          final parsed = double.tryParse(
                            _amountController.text.trim().replaceAll(',', ''),
                          );
                          if (parsed == null || parsed < 0) {
                            context.showAppMessage(
                                LocaleKeys.financeBackendInvalidAmount.tr());
                            return;
                          }
                          newAmountPiastres = (parsed * 100).round();
                        }
                        send(
                          () => serviceLocator<DecideFinanceDispute>()(
                            DecideFinanceDisputeParams(
                              disputeId: detail.disputeId,
                              decision: decision,
                              newAmountPiastres: newAmountPiastres,
                              note: _noteController.text,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                                LocaleKeys.financeBackendDisputeSent.tr());
                            context.pop();
                          },
                        );
                      },
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class StaffFinanceOverdueScreen extends StatelessWidget {
  const StaffFinanceOverdueScreen({super.key});

  static const List<String> _ages = ['lt30', '30to90', 'gt90'];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeMoreOverdue.tr());
    return AppLoadView<List<List<FinanceOverdueUnitRowEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final age in _ages)
            serviceLocator<GetFinanceOverdueUnits>()(
              GetFinanceOverdueUnitsParams(compoundId: compoundId, age: age),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(1),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, rangeIndex) {
        final rows = lists[rangeIndex];
        final unitCount = rows.isNotEmpty && rows.first.unitCount > 0
            ? rows.first.unitCount
            : rows.length;
        final totalPiastres = rows.isNotEmpty && rows.first.totalPiastres > 0
            ? rows.first.totalPiastres
            : rows.fold<int>(0, (sum, row) => sum + row.overduePiastres);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinanceOverdueBody(
                  ranges: [
                    '${LocaleKeys.financeOverdueUnder30.tr()} ${ltrIsolate('${lists[0].length}')}',
                    '${LocaleKeys.financeOverdueFrom30to90.tr()} ${ltrIsolate('${lists[1].length}')}',
                    '${LocaleKeys.financeOverdueOver90.tr()} ${ltrIsolate('${lists[2].length}')}',
                  ],
                  initialRangeIndex: rangeIndex,
                  onRangeSelected: context.read<SelectionCubit>().select,
                  facts: [
                    AppFactData(
                      number: ltrIsolate('$unitCount'),
                      words: LocaleKeys.financeOverdueUnits.tr(),
                    ),
                    AppFactData(
                      number: ltrIsolate(
                        formatThousands((totalPiastres / 100).round()),
                      ),
                      words: LocaleKeys.financeOverdueTotal.tr(),
                    ),
                  ],
                  actionLabel: LocaleKeys.financeBackendRestrictServices.tr(),
                  actionIcon: AppIcons.ban,
                  owners: [
                    for (final row in rows)
                      () {
                        final title = [row.unitName, row.ownerName]
                            .whereType<String>()
                            .join(' · ');
                        return FinanceOverdueOwnerEntity(
                          id: '${row.unitId}',
                          letter: firstLetter(title),
                          title: title,
                          restrictionId: row.restrictionId,
                          line: [
                            LocaleKeys.financeOverdueLine.tr(
                              namedArgs: {
                                'amount':
                                    formatMoney(row.overduePiastres / 100),
                                'days': ltrIsolate('${row.daysOverdue}'),
                              },
                            ),
                            if (row.restrictionId != null)
                              LocaleKeys.financeOverdueV2Restricted.tr(),
                          ].join(' · '),
                        );
                      }(),
                  ],
                  onLiftPressed: isBusy
                      ? null
                      : (owner) async {
                          final restrictionId = owner.restrictionId;
                          if (restrictionId == null) return;
                          await send(
                            () => serviceLocator<LiftServiceRestriction>()(
                                restrictionId),
                            onSuccess: (_) {
                              context.showAppMessage(
                                  LocaleKeys.financeOverdueV2Lifted.tr());
                            },
                          );
                          await reload();
                        },
                  onRemindPressed: isBusy
                      ? null
                      : (owner) async {
                          final unitId = int.tryParse(owner.id);
                          if (unitId == null) return;
                          await send(
                            () => serviceLocator<RestrictUnitServices>()(
                              RestrictUnitServicesParams(
                                unitId: unitId,
                                services: const [
                                  'facility_booking',
                                  'visitor_passes',
                                ],
                                reason: 'unpaid_dues',
                                note: LocaleKeys
                                    .financeBackendRestrictOverdueReason
                                    .tr(),
                              ),
                            ),
                            onSuccess: (_) {
                              context.showAppMessage(LocaleKeys
                                  .financeBackendServicesRestricted
                                  .tr());
                            },
                          );
                          await reload();
                        },
                ),
                if (rows.isEmpty)
                  AppStatusBody.message(
                    icon: AppIcons.circleCheck,
                    title: LocaleKeys.financeBackendNone.tr(),
                    line: '',
                  ),
              ],
            ),
          ),
        );
          },
        ),
      ),
    );
  }
}

class StaffFinanceReportsScreen extends StatelessWidget {
  const StaffFinanceReportsScreen({super.key});

  static const List<String> _ranges = ['6m', '1y', 'all'];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeMoreReports.tr());
    return AppLoadView<List<FinanceReportEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final range in _ranges)
            serviceLocator<GetFinanceReports>()(
              GetFinanceReportsParams(compoundId: compoundId, range: range),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, reports, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, periodIndex) {
        final report = reports[periodIndex];
        final totalCollectedPiastres = report.months.fold<int>(
          0,
          (sum, m) => sum + m.collectedPiastres,
        );
        final peakPiastres = report.months.fold<int>(
          0,
          (maxVal, m) =>
              m.collectedPiastres > maxVal ? m.collectedPiastres : maxVal,
        );
        return AppScaffold(
          backRow: backRow,
          body: FinanceReportsBody(
            periods: [
              LocaleKeys.financeReportsMonths6.tr(),
              LocaleKeys.financeReportsYear.tr(),
              LocaleKeys.financeReportsAllTime.tr(),
            ],
            initialPeriodIndex: periodIndex,
            onPeriodSelected: context.read<SelectionCubit>().select,
            bars: [
              for (final m in report.months)
                AppBarChartBarData(
                  label: m.month.length >= 7 ? m.month.substring(5) : m.month,
                  value: (m.collectedPiastres / 100000).round(),
                  peakLabel:
                      m.collectedPiastres == peakPiastres && peakPiastres > 0
                          ? formatMoney(m.collectedPiastres / 100)
                          : null,
                ),
            ],
            facts: [
              AppFactData(
                number: ltrIsolate(
                  formatThousands((totalCollectedPiastres / 100).round()),
                ),
                words: LocaleKeys.financeBackendTotalCollected.tr(),
              ),
              AppFactData(
                number: ltrIsolate(
                  formatThousands((report.overduePiastres / 100).round()),
                ),
                words: LocaleKeys.financeReportsOverdue.tr(),
              ),
              AppFactData(
                number: ltrIsolate(
                  formatThousands((report.refundedPiastres / 100).round()),
                ),
                words: LocaleKeys.financeReportsRefunded.tr(),
              ),
            ],
          ),
        );
          },
        ),
      ),
    );
  }
}

class StaffFinanceIssueScreen extends StatefulWidget {
  const StaffFinanceIssueScreen({super.key});

  @override
  State<StaffFinanceIssueScreen> createState() =>
      _StaffFinanceIssueScreenState();
}

class _StaffFinanceIssueScreenState extends State<StaffFinanceIssueScreen> {
  static const List<String> _periodCodes = ['monthly', 'quarterly', 'yearly'];

  late final TextEditingController _feeTypeController =
      TextEditingController(text: 'maintenance');
  late final TextEditingController _dueDateController =
      TextEditingController(text: _defaultDueDate());
  int _periodIndex = 0;
  FinanceInvoicePreviewEntity? _preview;

  static String _isoDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  static String _defaultPeriodStart() {
    final now = DateTime.now();
    return _isoDate(DateTime(now.year, now.month, 1));
  }

  static String _defaultDueDate() {
    final now = DateTime.now();
    return _isoDate(DateTime(now.year, now.month + 1, 1));
  }

  @override
  void dispose() {
    _feeTypeController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final count = preview?.count ?? 0;
    final total = preview?.totalPiastres ?? 0;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.financeHomeIssueInvoices.tr()),
        body: FinanceIssueBody(
          periods: [
            LocaleKeys.financeIssueMonthly.tr(),
            LocaleKeys.financeIssueQuarterly.tr(),
            LocaleKeys.financeIssueYearly.tr(),
          ],
          initialPeriodIndex: _periodIndex,
          onPeriodSelected: (index) => setState(() {
            _periodIndex = index;
            _preview = null;
          }),
          feeType: LocaleKeys.financeIssueMaintenanceFees.tr(),
          feeTypeController: _feeTypeController,
          units: LocaleKeys.financeIssueAllUnits.tr(),
          dueDate: _dueDateController.text,
          dueDateController: _dueDateController,
          facts: [
            AppFactData(
              number: ltrIsolate('$count'),
              words: LocaleKeys.financeIssueToIssue.tr(),
            ),
            AppFactData(
              number: ltrIsolate(formatThousands((total / 100).round())),
              words: LocaleKeys.financeIssueTotal.tr(),
            ),
          ],
        ),
        pinned: AppPinnedActions(
          secondary: AppSecondaryButton(
            label: LocaleKeys.financeIssuePreview.tr(),
            icon: AppIcons.eye,
            onPressed: isBusy
                ? null
                : () => send<FinanceInvoicePreviewEntity>(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<PreviewFinanceInvoiceRun>()(
                          PreviewFinanceInvoiceRunParams(
                            compoundId: compoundId,
                            billType: _feeTypeController.text.trim().isEmpty
                                ? 'maintenance'
                                : _feeTypeController.text.trim(),
                            period: _periodCodes[_periodIndex],
                            periodStart: _defaultPeriodStart(),
                            dueOn: _dueDateController.text.trim(),
                            unitIds: null,
                          ),
                        ),
                      ),
                      onSuccess: (result) => setState(() => _preview = result),
                    ),
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.financeIssueIssueCount
                .tr(namedArgs: {'count': '$count'}),
            icon: AppIcons.filePlus,
            isLoading: isBusy,
            onPressed: () async {
              final currentPreview = _preview;
              if (currentPreview == null) {
                context
                    .showAppMessage(LocaleKeys.financeBackendPreviewFirst.tr());
                return;
              }
              final confirmed = await showAppConfirmSheet(
                context,
                icon: AppIcons.filePlus,
                title: LocaleKeys.financeIssueConfirmTitle
                    .tr(namedArgs: {'count': '${currentPreview.count}'}),
                message: LocaleKeys.financeIssueConfirmLine.tr(),
                confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
                confirmIcon: AppIcons.check,
                cancelLabel: LocaleKeys.commonBack.tr(),
              );
              if (!confirmed || !context.mounted) return;
              await send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<IssueFinanceInvoiceRun>()(
                    IssueFinanceInvoiceRunParams(
                      compoundId: compoundId,
                      billType: _feeTypeController.text.trim().isEmpty
                          ? 'maintenance'
                          : _feeTypeController.text.trim(),
                      period: _periodCodes[_periodIndex],
                      periodStart: _defaultPeriodStart(),
                      dueOn: _dueDateController.text.trim(),
                      unitIds: null,
                      expectedCount: currentPreview.count,
                      expectedTotalPiastres: currentPreview.totalPiastres,
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.financeBackendInvoicesIssued.tr());
                  context.go(FinanceRoutes.invoices);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class StaffFinanceRegistrationScreen extends StatelessWidget {
  const StaffFinanceRegistrationScreen({
    super.key,
    required this.registrationId,
  });

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeRegistrationTitle.tr());
    return AppLoadView<FinanceRegistrationReviewEntity>(
      load: () =>
          serviceLocator<GetFinanceRegistrationReview>()(registrationId),
      backRow: backRow,
      builder: (context, review, reload) {
        final name = review.name ?? '';
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FinanceRegistrationBody(
              letter: firstLetter(name),
              name: name,
              line: review.unitName != null
                  ? LocaleKeys.financeRegistrationOwnerOf
                      .tr(namedArgs: {'unit': review.unitName!})
                  : (review.role ?? ''),
              facts: [
                if (review.status != null)
                  AppInfoLineData(
                    icon: AppIcons.keyRound,
                    label: LocaleKeys.financeRegistrationUnitStatus.tr(),
                    value: review.status!,
                  ),
                AppInfoLineData(
                  icon: AppIcons.wallet,
                  label: LocaleKeys.financeBackendOpenDues.tr(),
                  value: review.openDuesPiastres == 0
                      ? LocaleKeys.financeRegistrationNone.tr()
                      : formatMoney(review.openDuesPiastres / 100),
                ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.financeRegistrationHint
                  .tr(namedArgs: {'name': name}),
              secondary: AppSecondaryButton(
                label: LocaleKeys.financeRegistrationSuspend.tr(),
                icon: AppIcons.circlePause,
                onPressed: isBusy
                    ? null
                    : () => send(
                          () => serviceLocator<HoldFinanceRegistration>()(
                            HoldFinanceRegistrationParams(
                              registrationId: review.id,
                              note:
                                  LocaleKeys.financeBackendFinanceNoteHold.tr(),
                              expectedVersion: review.version,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                                LocaleKeys.financeBackendRegistrationHeld.tr());
                            context.pop();
                          },
                        ),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.financeRegistrationConfirm.tr(),
                icon: AppIcons.badgeCheck,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<ConfirmFinanceRegistration>()(
                    ConfirmFinanceRegistrationParams(
                      registrationId: review.id,
                      note: LocaleKeys.financeBackendFinanceNoteOk.tr(),
                      expectedVersion: review.version,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.financeBackendRegistrationConfirmed.tr());
                    context.pop();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class StaffFinanceRefundScreen extends StatelessWidget {
  const StaffFinanceRefundScreen({super.key, required this.refundId});

  final String refundId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeRefundTitle.tr());
    final languageCode = context.locale.languageCode;
    return AppLoadView<FinanceRefundDetailEntity>(
      load: () => serviceLocator<GetRefundDetail>()(refundId),
      backRow: backRow,
      builder: (context, refund, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: FinanceSummaryBodyWidget(
            statusIcon: switch (refund.status) {
              'rejected' => AppIcons.ban,
              'completed' || 'approved' => AppIcons.circleCheck,
              _ => AppIcons.clockAlert,
            },
            statusLabel: switch (refund.status) {
              'rejected' => LocaleKeys.financeBackendRefundRejected.tr(),
              'completed' => LocaleKeys.financeBackendRefundCompleted.tr(),
              'approved' => LocaleKeys.financeBackendRefundApproved.tr(),
              _ => LocaleKeys.financeRefundAwaitingYou.tr(),
            },
            amount: formatMoney(refund.amountPiastres / 100),
            line: [refund.requestedByName, refund.receiptNumber]
                .whereType<String>()
                .join(' · '),
            facts: [
              if (refund.facilityTitle case final facility?)
                AppInfoLineData(
                  icon: AppIcons.calendar,
                  label: LocaleKeys.financeRefundBooking.tr(),
                  value: [
                    facility,
                    if (refund.bookingStartsAt case final startsAt?)
                      dayAndDateOf(startsAt, languageCode),
                  ].join(' · '),
                ),
              if (refund.cancelledAt case final cancelledAt?)
                AppInfoLineData(
                  icon: AppIcons.clock,
                  label: LocaleKeys.financeRefundCancellation.tr(),
                  value: formatClock(clockOf(cancelledAt)),
                ),
              if (refund.customerReason ?? refund.reason case final reason?)
                AppInfoLineData(
                  icon: AppIcons.messageSquareWarning,
                  label: LocaleKeys.financeRefundReason.tr(),
                  value: reason,
                ),
            ],
          ),
          pinned: refund.status == 'pending' || refund.status == 'requested'
              ? AppPinnedActions(
                  secondary: AppSecondaryButton(
                    label: LocaleKeys.financeBackendRejectRefund.tr(),
                    icon: AppIcons.ban,
                    onPressed: isBusy
                        ? null
                        : () => send(
                              () => serviceLocator<RejectRefundException>()(
                                RejectRefundExceptionParams(
                                  refundId: refund.refundId,
                                  reason: LocaleKeys
                                      .financeBackendRefundRejectReason
                                      .tr(),
                                ),
                              ),
                              onSuccess: (_) {
                                context.showAppMessage(LocaleKeys
                                    .financeBackendRefundRejectedDone
                                    .tr());
                                context.pop();
                              },
                            ),
                  ),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.financeBackendAcceptRefund.tr(),
                    icon: AppIcons.check,
                    isLoading: isBusy,
                    onPressed: () => send(
                      () => serviceLocator<AcceptRefundException>()(
                        refund.refundId,
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.financeBackendRefundAccepted.tr());
                        context.pop();
                      },
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// The finance home with a backend (`finance_home`): collection rate, late
/// units and what waits for a decision (opens the matching list).
class StaffFinanceHomeScreen extends StatelessWidget {
  const StaffFinanceHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<FinanceHomeEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetFinanceHome>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, home, reload) => AppScaffold(
        surface: AppSurface.dark,
        hasTabBar: true,
        extendsBehindStatusBar: true,
        body: FinanceHomeBody(
          staffName: StaffCompound.nameOr(
            LocaleKeys.rolesFinanceTitle.tr(),
            languageCode: context.locale.languageCode,
          ),
          roleLine: LocaleKeys.rolesFinanceTitle.tr(),
          collectionRate: ltrIsolate('${home.collectionPercent}%'),
          overdueUnits: home.lateUnits,
          decisions: [
            FinanceDecisionEntity(
              id: 'refunds',
              kind: FinanceDecisionKind.refund,
              icon: AppIcons.undo2,
              title: LocaleKeys.financeHomeTilesRefunds.tr(),
              line: '',
              count: home.pendingRefunds,
            ),
            FinanceDecisionEntity(
              id: 'disputes',
              kind: FinanceDecisionKind.dispute,
              icon: AppIcons.messageSquareWarning,
              title: LocaleKeys.financeHomeTilesDisputes.tr(),
              line: '',
              count: home.pendingDisputes,
            ),
            FinanceDecisionEntity(
              id: 'registrations',
              kind: FinanceDecisionKind.registration,
              icon: AppIcons.userPlus,
              title: LocaleKeys.financeHomeTilesRegistrations.tr(),
              line: '',
              count: home.pendingRegistrations,
            ),
          ],
          onOverduePressed: () => context.push(FinanceRoutes.overdue),
          onDecisionPressed: (decision) async {
            switch (decision.kind) {
              case FinanceDecisionKind.refund:
                context.go(FinanceRoutes.refunds);
              case FinanceDecisionKind.dispute:
                await context.push(FinanceRoutes.disputes);
                await reload();
              case FinanceDecisionKind.registration:
                await context.push(FinanceRoutes.registrations);
                await reload();
            }
          },
          onNotificationsPressed: () =>
              context.push(FinanceRoutes.notifications),
          onCollectionPressed: () => context.push(FinanceRoutes.reports),
          onIssuePressed: () => context.push(FinanceRoutes.issue),
        ),
      ),
    );
  }
}

/// Invoices, payments or refunds with a backend, with their filters.
class StaffFinanceListScreen extends StatelessWidget {
  const StaffFinanceListScreen({super.key, required this.kind});

  final FinanceListKind kind;

  static String _methodLabel(String? code) => switch (code) {
        'card' => LocaleKeys.financeBackendMethodCard.tr(),
        'wallet' => LocaleKeys.financeBackendMethodWallet.tr(),
        'apple_pay' => 'Apple Pay',
        'google_pay' => 'Google Pay',
        'deposit' => LocaleKeys.financeBackendMethodDeposit.tr(),
        _ => '',
      };

  static String _purposeLabel(String? code) => switch (code) {
        'bills' => LocaleKeys.financeBackendPurposeBills.tr(),
        'booking' => LocaleKeys.financeBackendPurposeBooking.tr(),
        'deposit_topup' => LocaleKeys.financeBackendPurposeTopup.tr(),
        _ => '',
      };

  static String _refundReasonLabel(String? code) => switch (code) {
        'booking_free_cancel' =>
          LocaleKeys.financeBackendRefundFreeCancel.tr(),
        'facility_closed' => LocaleKeys.financeBackendRefundFacilityClosed.tr(),
        'booking_expired' => LocaleKeys.financeBackendRefundExpired.tr(),
        'exception_approved' || 'other' =>
          LocaleKeys.financeBackendRefundException.tr(),
        'dispute' => LocaleKeys.financeBackendRefundDispute.tr(),
        _ => '',
      };

  String _lineOf(FinanceRowEntity row) {
    final at = row.happenedAt;
    final parts = switch (kind) {
      FinanceListKind.invoices => [row.line],
      FinanceListKind.payments => [
          if (row.status == 'failed') LocaleKeys.financeBackendPaymentFailed.tr(),
          _purposeLabel(row.purpose),
          _methodLabel(row.method),
          if (at != null) formatClock(clockOf(at)),
        ],
      FinanceListKind.refunds => [
          _refundReasonLabel(row.reason),
          row.line,
        ],
    };
    return parts.where((part) => part.isNotEmpty).join(' · ');
  }

  List<String> get _filterCodes => switch (kind) {
        FinanceListKind.invoices => const ['due', 'overdue', 'paid'],
        FinanceListKind.payments => financePaymentRangeCodes,
        FinanceListKind.refunds => const ['pending', 'automatic', 'rejected'],
      };

  List<String> get _filterLabels => switch (kind) {
        FinanceListKind.invoices => [
            LocaleKeys.financeInvoicesDue.tr(),
            LocaleKeys.financeInvoicesOverdue.tr(),
            LocaleKeys.financeInvoicesPaid.tr(),
          ],
        FinanceListKind.payments => [
            LocaleKeys.commonToday.tr(),
            LocaleKeys.financePaymentsWeek.tr(),
            LocaleKeys.financePaymentV2Month.tr(),
            LocaleKeys.commonAll.tr(),
          ],
        FinanceListKind.refunds => [
            LocaleKeys.financeRefundsPending.tr(),
            LocaleKeys.financeRefundsAutomatic.tr(),
            LocaleKeys.financeRefundsRejected.tr(),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, icon) = switch (kind) {
      FinanceListKind.invoices => (
          LocaleKeys.financeInvoicesTitle.tr(),
          LocaleKeys.financeInvoicesSubtitle.tr(),
          AppIcons.fileText,
        ),
      FinanceListKind.payments => (
          LocaleKeys.financePaymentsTitle.tr(),
          LocaleKeys.financePaymentsSubtitle.tr(),
          AppIcons.creditCard,
        ),
      FinanceListKind.refunds => (
          LocaleKeys.financeRefundsTitle.tr(),
          LocaleKeys.financeRefundsSubtitle.tr(),
          AppIcons.undo2,
        ),
    };
    final codes = _filterCodes;
    final labels = _filterLabels;
    return AppLoadView<List<List<FinanceRowEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final filter in codes)
            serviceLocator<GetFinanceRows>()(GetFinanceRowsParams(
              compoundId: compoundId,
              kind: kind,
              filter: filter,
            )),
        ]),
      ),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) =>
            SelectionCubit(kind == FinanceListKind.invoices ? 1 : 0),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
        final rows = lists[filterIndex];
        return AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FinanceAmountListBodyWidget(
              title: title,
              subtitle: subtitle,
              filters: [
                for (var i = 0; i < labels.length; i++)
                  '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
              ],
              initialFilterIndex: filterIndex,
              onFilterSelected: context.read<SelectionCubit>().select,
              onRowPressed: (row) async {
                await context.push(switch (kind) {
                  FinanceListKind.invoices => FinanceRoutes.invoice(row.id),
                  FinanceListKind.payments => FinanceRoutes.payment(row.id),
                  FinanceListKind.refunds => FinanceRoutes.refund(row.id),
                });
                await reload();
              },
              rows: [
                for (final row in rows)
                  FinanceAmountRowEntity(
                    id: row.id,
                    icon: icon,
                    title: row.title,
                    line: _lineOf(row),
                    amount: formatMoney(row.amountPiastres / 100),
                  ),
              ],
            ),
            if (rows.isEmpty)
              AppStatusBody.message(
                icon: icon,
                title: LocaleKeys.financeBackendNone.tr(),
                line: '',
              ),
          ],
        ),
      );
          },
        ),
      ),
    );
  }
}

class FinanceDisputeBody extends StatelessWidget {
  const FinanceDisputeBody({
    super.key,
    required this.title,
    required this.residentName,
    required this.residentText,
    required this.decisions,
    this.initialDecisionIndex = 0,
    this.onDecisionSelected,
    this.newAmountController,
    this.newAmountLabel,
    this.noteController,
    this.noteLabel,
  });

  final String title;
  final String residentName;
  final String residentText;
  final List<AppChoiceData> decisions;
  final int initialDecisionIndex;
  final ValueChanged<int>? onDecisionSelected;
  final TextEditingController? newAmountController;
  final String? newAmountLabel;
  final TextEditingController? noteController;
  final String? noteLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinanceDisputeCardWidget(
              title: title,
              residentName: residentName,
              residentText: residentText),
          Gap.h24,
          Text(LocaleKeys.financeDisputeDecision.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
            options: decisions,
            initialIndex: initialDecisionIndex,
            onSelected: onDecisionSelected,
          ),
          if (newAmountController != null) ...[
            Gap.h12,
            AppTextField(
              label: newAmountLabel ?? LocaleKeys.financeDisputeReduce.tr(),
              icon: AppIcons.percent,
              controller: newAmountController,
              keyboardType: TextInputType.number,
            ),
          ],
          if (noteController != null) ...[
            Gap.h12,
            AppTextField(
              label: noteLabel ?? LocaleKeys.financeDisputeDecision.tr(),
              icon: AppIcons.messageSquare,
              controller: noteController,
            ),
          ],
        ],
      ),
    );
  }
}

class FinanceDisputeCardWidget extends StatelessWidget {
  const FinanceDisputeCardWidget({
    super.key,
    required this.title,
    required this.residentName,
    required this.residentText,
    this.onReceiptPressed,
  });

  final String title;
  final String residentName;
  final String residentText;
  final VoidCallback? onReceiptPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(
              icon: AppIcons.messageSquareWarning,
              label: LocaleKeys.financeDisputeNewDispute.tr()),
          Gap.h8,
          Text(title, style: AppTextStyles.navTitle.tint(palette.text)),
          Gap.h16,
          Text(
            LocaleKeys.financeDisputeWrote
                .tr(namedArgs: {'name': residentName}),
            style: AppTextStyles.label.tint(palette.textSecondary),
          ),
          Gap.h8,
          Text(residentText, style: AppTextStyles.body.tint(palette.text)),
          Gap.h12,
          AppDocumentRow(
            icon: AppIcons.receipt,
            name: LocaleKeys.financeDisputeReceipt.tr(),
            status: LocaleKeys.financeDisputeAttachedByResident.tr(),
            isAttached: true,
            viewLabel: LocaleKeys.commonView.tr(),
            captureLabel: LocaleKeys.commonCapture.tr(),
            onView: onReceiptPressed ?? () {},
          ),
        ],
      ),
    );
  }
}

class FinanceHomeBody extends StatelessWidget {
  const FinanceHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.collectionRate,
    required this.overdueUnits,
    required this.decisions,
    this.onOverduePressed,
    this.onDecisionPressed,
    this.onIssuePressed,
    this.onNotificationsPressed,
    this.onCollectionPressed,
  });

  final String staffName;
  final String roleLine;
  final String collectionRate;
  final int overdueUnits;
  final List<FinanceDecisionEntity> decisions;
  final VoidCallback? onOverduePressed;
  final ValueChanged<FinanceDecisionEntity>? onDecisionPressed;
  final VoidCallback? onIssuePressed;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onCollectionPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHomeHeader(
                letter: firstLetter(staffName),
                greeting: LocaleKeys.commonGoodMorning
                    .tr(namedArgs: {'name': staffName.split(' ').first}),
                line: roleLine,
                onNotificationsPressed: onNotificationsPressed,
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                    number: collectionRate,
                    label: LocaleKeys.financeHomeCollection.tr(),
                    onTap: onCollectionPressed),
                endTile: AppLimeTile(
                  number: '$overdueUnits',
                  label: LocaleKeys.financeHomeOverdueUnits.tr(),
                  onTap: onOverduePressed,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(title: LocaleKeys.financeHomeTilesTitle.tr()),
              IntrinsicHeight(
                child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final decision in decisions) ...[
                    if (decision != decisions.first) Gap.w8,
                    Expanded(
                      child: FinanceHomeDecisionTileWidget(
                        decision: decision,
                        onPressed: onDecisionPressed == null
                            ? null
                            : () => onDecisionPressed!(decision),
                      ),
                    ),
                  ],
                ],
              ),
              ),
              Gap.h12,
              AppSecondaryButton(
                label: LocaleKeys.financeHomeIssueInvoices.tr(),
                icon: AppIcons.filePlus,
                onPressed: onIssuePressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FinanceHomeDecisionTileWidget extends StatelessWidget {
  const FinanceHomeDecisionTileWidget(
      {super.key, required this.decision, this.onPressed});

  final FinanceDecisionEntity decision;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: decision.title,
      builder: (context, pressed) => Container(
        padding: EdgeInsets.all(AppSpace.s12),
        decoration: BoxDecoration(
          border: palette.cardBorder,
          color: pressed ? palette.pressed : palette.card,
          borderRadius: AppRadii.cardAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSizes.avatar,
              height: AppSizes.avatar,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  border: palette.circleBorder,
                  color: palette.circle,
                  shape: BoxShape.circle),
              child: Icon(decision.icon,
                  size: AppSizes.icon, color: palette.iconPlain),
            ),
            Gap.h12,
            Text(ltrIsolate('${decision.count}'),
                style: AppTextStyles.bigNumber.tint(palette.text)),
            Text(decision.title,
                style: AppTextStyles.label.tint(palette.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class FinanceIssueBody extends StatelessWidget {
  const FinanceIssueBody({
    super.key,
    required this.periods,
    required this.feeType,
    required this.units,
    required this.dueDate,
    required this.facts,
    this.initialPeriodIndex = 0,
    this.onPeriodSelected,
    this.feeTypeController,
    this.dueDateController,
  });

  final List<String> periods;
  final String feeType;
  final String units;
  final String dueDate;
  final List<AppFactData> facts;
  final int initialPeriodIndex;
  final ValueChanged<int>? onPeriodSelected;
  final TextEditingController? feeTypeController;
  final TextEditingController? dueDateController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSelectableSegmentedControl(
                  labels: periods,
                  initialIndex: initialPeriodIndex,
                  onSelected: onPeriodSelected,
                  isOnCard: true,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.financeIssueFeeType.tr(),
                  icon: AppIcons.receipt,
                  controller: feeTypeController,
                  initialValue: feeTypeController == null ? feeType : null,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.financeIssueUnits.tr(),
                  icon: AppIcons.building,
                  initialValue: units,
                  isReadOnly: feeTypeController != null,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.financeIssueDueDate.tr(),
                  icon: AppIcons.calendar,
                  controller: dueDateController,
                  initialValue: dueDateController == null ? dueDate : null,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(child: AppFactList(facts: facts)),
        ],
      ),
    );
  }
}

class FinanceMoreBody extends StatelessWidget {
  const FinanceMoreBody({
    super.key,
    required this.newDisputes,
    required this.overdueUnits,
    this.onDisputesPressed,
    this.onOverduePressed,
    this.onReportsPressed,
    this.onSignOutPressed,
  });

  final int newDisputes;
  final int overdueUnits;
  final VoidCallback? onDisputesPressed;
  final VoidCallback? onOverduePressed;
  final VoidCallback? onReportsPressed;
  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacedColumn(
                children: [
                  AppListRowCard(
                    icon: AppIcons.messageSquareWarning,
                    title: LocaleKeys.financeMoreDisputes.tr(),
                    subtitle: LocaleKeys.financeMoreDisputesLine
                        .tr(namedArgs: {'count': '$newDisputes'}),
                    onTap: onDisputesPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.clockAlert,
                    title: LocaleKeys.financeMoreOverdue.tr(),
                    subtitle: LocaleKeys.financeMoreOverdueLine
                        .tr(namedArgs: {'count': '$overdueUnits'}),
                    onTap: onOverduePressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.chartColumn,
                    title: LocaleKeys.financeMoreReports.tr(),
                    subtitle: LocaleKeys.financeMoreReportsLine.tr(),
                    onTap: onReportsPressed,
                  ),
                ],
              ),
              Gap.h24,
              AppSecondaryButton(
                label: LocaleKeys.commonSignOut.tr(),
                icon: AppIcons.logOut,
                onPressed: onSignOutPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FinanceOverdueBody extends StatelessWidget {
  const FinanceOverdueBody({
    super.key,
    required this.ranges,
    required this.facts,
    required this.owners,
    this.initialRangeIndex = 1,
    this.onRangeSelected,
    this.actionLabel,
    this.actionIcon,
    this.onRemindPressed,
    this.onLiftPressed,
  });

  final List<String> ranges;
  final List<AppFactData> facts;
  final List<FinanceOverdueOwnerEntity> owners;
  final int initialRangeIndex;
  final ValueChanged<int>? onRangeSelected;
  final String? actionLabel;
  final IconData? actionIcon;
  final ValueChanged<FinanceOverdueOwnerEntity>? onRemindPressed;
  final ValueChanged<FinanceOverdueOwnerEntity>? onLiftPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: ranges,
          initialIndex: initialRangeIndex,
          onSelected: onRangeSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(child: AppFactList(facts: facts)),
              Gap.h12,
              AppSpacedColumn(
                children: [
                  for (final owner in owners)
                    AppListRowCard(
                      letter: owner.letter,
                      title: owner.title,
                      subtitle: owner.line,
                      trailing: owner.restrictionId != null
                          ? AppSmallPillButton(
                              label: LocaleKeys.financeOverdueV2Lift.tr(),
                              icon: AppIcons.lockOpen,
                              isFilled: false,
                              onPressed: () => onLiftPressed?.call(owner),
                            )
                          : AppSmallPillButton(
                              label: actionLabel ??
                                  LocaleKeys.financeOverdueRemind.tr(),
                              icon: actionIcon ?? AppIcons.bell,
                              isFilled: true,
                              onPressed: () => onRemindPressed?.call(owner),
                            ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FinanceRegistrationBody extends StatelessWidget {
  const FinanceRegistrationBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.facts,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}

class FinanceReportsBody extends StatelessWidget {
  const FinanceReportsBody({
    super.key,
    required this.periods,
    required this.bars,
    required this.facts,
    this.initialPeriodIndex = 0,
    this.onPeriodSelected,
  });

  final List<String> periods;
  final List<AppBarChartBarData> bars;
  final List<AppFactData> facts;
  final int initialPeriodIndex;
  final ValueChanged<int>? onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: periods,
          initialIndex: initialPeriodIndex,
          onSelected: onPeriodSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBarChart(
                  title: LocaleKeys.financeReportsMonthly.tr(),
                  bars: bars,
                  followsTextDirection: true),
              Gap.h12,
              AppCard(child: AppFactList(facts: facts)),
            ],
          ),
        ),
      ],
    );
  }
}

class FinanceAmountListBodyWidget extends StatelessWidget {
  const FinanceAmountListBodyWidget({
    super.key,
    required this.filters,
    required this.rows,
    this.title,
    this.subtitle,
    this.initialFilterIndex = 0,
    this.onRowPressed,
    this.onFilterSelected,
  });

  final String? title;
  final String? subtitle;
  final List<String> filters;
  final int initialFilterIndex;
  final List<FinanceAmountRowEntity> rows;
  final ValueChanged<FinanceAmountRowEntity>? onRowPressed;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) AppPageHeader(title: title!, subtitle: subtitle),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final row in rows)
                AppListRowCard(
                  icon: row.icon,
                  title: row.title,
                  subtitle: row.line,
                  trailing: AppAmountTrailing(amount: row.amount),
                  onTap: onRowPressed == null ? null : () => onRowPressed!(row),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class FinanceSummaryBodyWidget extends StatelessWidget {
  const FinanceSummaryBodyWidget({
    super.key,
    required this.statusIcon,
    required this.statusLabel,
    required this.amount,
    required this.line,
    required this.facts,
  });

  final IconData statusIcon;
  final String statusLabel;
  final String amount;
  final String line;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(icon: statusIcon, label: statusLabel),
            title: amount,
            line: line,
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
