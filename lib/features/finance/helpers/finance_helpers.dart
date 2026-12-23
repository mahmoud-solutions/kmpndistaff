import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/helpers/helper_functions.dart';
import '../../../core/localization/locale_keys.dart';
import '../../../core/theme/app_icons.dart';
import '../../shift/presentation/helpers/shift_time_formatting.dart';
import '../domain/entities/finance_backend_entities.dart';
import '../domain/entities/finance_bill_detail_entity.dart';
import '../domain/entities/finance_payment_detail_entity.dart';
import '../domain/entities/finance_unit_targets_entity.dart';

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
