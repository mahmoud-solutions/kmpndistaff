import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../core/helpers/helper_functions.dart';
import '../../../core/localization/locale_keys.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/json_x.dart';
import '../../../core/widgets/app_info_line_data.dart';
import '../domain/entities/resident_document_entity.dart';
import '../domain/entities/residents_backend_entities.dart';
import '../domain/entities/residents_document_entity.dart';
import '../domain/entities/residents_inbox_category_entity.dart';
import '../domain/entities/unit_suspension_entity.dart';

const List<String> visitorRuleKinds = ['visitor', 'worker', 'delivery'];

const List<String> unitSuspensionKinds = [
  'finishing_works',
  'legal_dispute',
  'unsold',
];

String getDateText(DateTime? date) {
  if (date == null) return '';
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return ltrIsolate('${date.year}-$month-$day');
}

String getDateValue(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String getMembersCountText(int count) {
  if (count <= 0) return LocaleKeys.residentsBackendMembersNone.tr();
  if (count == 1) return LocaleKeys.residentsBackendMembersOne.tr();
  if (count == 2) return LocaleKeys.residentsBackendMembersTwo.tr();
  final countText = ltrIsolate('$count');
  if (count <= 10) {
    return LocaleKeys.residentsBackendMembersFew
        .tr(namedArgs: {'count': countText});
  }
  return LocaleKeys.residentsBackendMembersMany
      .tr(namedArgs: {'count': countText});
}

bool getIsSearchQueryReady(String query) {
  final text = query.trim();
  return text.isEmpty || text.length >= 2;
}

List<ResidentSearchRowEntity> getResidentsOfFilter(
    List<ResidentSearchRowEntity> rows, int filterIndex) {
  return rows
      .where((row) => switch (filterIndex) {
            1 => row.role?.startsWith('owner') ?? false,
            2 => row.role == 'tenant',
            3 => row.role == 'company',
            _ => true,
          })
      .toList();
}

IconData getDocumentIcon(String kind) => switch (kind) {
      'id_front' || 'id_back' || 'passport' => AppIcons.idCard,
      'deed' => AppIcons.fileCheck,
      'sale_contract' || 'lease_contract' || 'assignment' =>
        AppIcons.fileSignature,
      _ => AppIcons.fileText,
    };

String getDocumentTitle(ResidentDocumentEntity document, String languageCode) {
  final arabic = document.titleArabic;
  final english = document.titleEnglish;
  if (languageCode == 'en' && english != null && english.isNotEmpty) {
    return english;
  }
  return arabic ?? english ?? document.kind;
}

String getDocumentStatusText(ResidentDocumentEntity document) {
  final review = switch (document.reviewStatus) {
    'matched' => LocaleKeys.residentsBackendDocMatched.tr(),
    'not_matched' => LocaleKeys.residentsBackendDocNotMatched.tr(),
    'rejected' => LocaleKeys.residentsBackendDocRejected.tr(),
    _ => LocaleKeys.residentsBackendDocPending.tr(),
  };
  final expiry = document.expiryDate;
  return [
    review,
    getDateText(document.docDate),
    if (expiry != null)
      LocaleKeys.residentsBackendDocExpires
          .tr(namedArgs: {'date': getDateText(expiry)}),
  ].where((part) => part.isNotEmpty).join(' · ');
}

String getUnitSuspensionKindText(String kind) => switch (kind) {
      'legal_dispute' => LocaleKeys.residentsSuspendDispute.tr(),
      'unsold' => LocaleKeys.residentsSuspendUnsold.tr(),
      _ => LocaleKeys.residentsSuspendFinishing.tr(),
    };

String getUnitSuspensionLine(UnitSuspensionEntity suspension) {
  final endsOn = suspension.endsOn;
  return LocaleKeys.residentsBackendSuspendActive.tr(namedArgs: {
    'reason': getUnitSuspensionKindText(suspension.kind),
    'from': getDateText(suspension.startsOn),
    'until': endsOn == null
        ? LocaleKeys.residentsBackendSuspendOpenEnded.tr()
        : LocaleKeys.residentsBackendSuspendUntil
            .tr(namedArgs: {'date': getDateText(endsOn)}),
  });
}

int getUnitSuspensionKindIndex(String? kind) {
  final index = unitSuspensionKinds.indexOf(kind ?? '');
  return index < 0 ? 0 : index;
}

String getCardKindText(String kind) => switch (kind) {
      'rfid_fob' => LocaleKeys.residentsBackendCardKindRfid.tr(),
      'app_qr' || 'printed_qr' => LocaleKeys.residentsBackendCardKindQr.tr(),
      'plate' => LocaleKeys.residentsBackendCardKindPlate.tr(),
      _ => LocaleKeys.residentsBackendCardKindCard.tr(),
    };

IconData getCardIcon(String kind) => switch (kind) {
      'rfid_fob' => AppIcons.keyRound,
      'app_qr' || 'printed_qr' => AppIcons.qrCode,
      'plate' => AppIcons.car,
      _ => AppIcons.creditCard,
    };

String getCardStatusText(String? status) => switch (status) {
      'blocked' => LocaleKeys.residentsBackendCardStatusBlocked.tr(),
      'replaced' => LocaleKeys.residentsBackendCardStatusReplaced.tr(),
      _ => LocaleKeys.residentsBackendCardStatusActive.tr(),
    };

String getCardLine(ResidentCardRowEntity card) => [
      getCardKindText(card.kind),
      card.unitName,
      card.serial,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' · ');

String getVisitorRuleKindText(String kind) => switch (kind) {
      'worker' => LocaleKeys.residentsBackendRuleKindWorker.tr(),
      'delivery' => LocaleKeys.residentsBackendRuleKindDelivery.tr(),
      _ => LocaleKeys.residentsBackendRuleKindVisitor.tr(),
    };

IconData getVisitorRuleIcon(String kind) => switch (kind) {
      'worker' => AppIcons.hardHat,
      'delivery' => AppIcons.truck,
      _ => AppIcons.users,
    };

List<VisitorRuleEntity> getAllVisitorRules(List<VisitorRuleEntity> rules) => [
      for (final kind in visitorRuleKinds)
        rules.where((rule) => rule.kind == kind).firstOrNull ??
            VisitorRuleEntity(kind: kind),
    ];

List<ResidentsDocumentEntity> getResidentsDocumentEntities(
        List<ResidentDocumentEntity> documents, String languageCode) =>
    [
      for (final document in documents)
        ResidentsDocumentEntity(
          id: '${document.id}',
          icon: getDocumentIcon(document.kind),
          name: getDocumentTitle(document, languageCode),
          status: getDocumentStatusText(document),
          isAttached: document.hasFile,
        ),
    ];

const List<String> residentsInboxCategoryKinds = [
  'registration',
  'tenant_request',
  'household_member',
  'listing',
];

String getInboxCategoryTitle(String kind) => switch (kind) {
      'tenant_request' => LocaleKeys.residentsBackendInboxTenants.tr(),
      'household_member' => LocaleKeys.residentsBackendInboxHousehold.tr(),
      'listing' => LocaleKeys.residentsBackendInboxListings.tr(),
      _ => LocaleKeys.residentsBackendInboxRegistrations.tr(),
    };

IconData getInboxCategoryIcon(String kind) => switch (kind) {
      'tenant_request' => AppIcons.keyRound,
      'household_member' => AppIcons.users,
      'listing' => AppIcons.tag,
      _ => AppIcons.userPlus,
    };

List<ResidentsInboxRowEntity> getInboxRowsOfKind(
        List<ResidentsInboxRowEntity> rows, String kind) =>
    rows.where((row) => row.kind == kind).toList();

List<ResidentsInboxCategoryEntity> getResidentsInboxCategories(
        List<ResidentsInboxRowEntity> rows) =>
    [
      for (final kind in residentsInboxCategoryKinds)
        ResidentsInboxCategoryEntity(
          kind: kind,
          icon: getInboxCategoryIcon(kind),
          title: getInboxCategoryTitle(kind),
          count: getInboxRowsOfKind(rows, kind).length,
        ),
    ];

List<AppInfoLineData> getTenantRequestFacts(Map<String, dynamic> summary) {
  final phone = summary.readStringOrNull('tenant_phone');
  final last4 = summary.readStringOrNull('tenant_national_id_last4');
  final startsOn = summary.readLocalDateTimeOrNull('lease_starts_on');
  final endsOn = summary.readLocalDateTimeOrNull('lease_ends_on');
  final family = summary.readListOfMaps('family');
  final requestedOn = summary.readLocalDateTimeOrNull('created_at');
  return [
    if (summary.readStringOrNull('tenant_name') case final name?)
      AppInfoLineData(
        icon: AppIcons.user,
        label: LocaleKeys.residentsBackendTenantName.tr(),
        value: name,
      ),
    if (summary.readStringOrNull('unit_name') case final unitName?)
      AppInfoLineData(
        icon: AppIcons.building,
        label: LocaleKeys.residentsBackendTenantUnit.tr(),
        value: unitName,
      ),
    if (summary.readStringOrNull('requested_by_name') case final owner?)
      AppInfoLineData(
        icon: AppIcons.keyRound,
        label: LocaleKeys.residentsBackendTenantRequestedBy.tr(),
        value: owner,
      ),
    if (startsOn != null)
      AppInfoLineData(
        icon: AppIcons.calendar,
        label: LocaleKeys.residentsBackendTenantLease.tr(),
        value: [getDateText(startsOn), getDateText(endsOn)]
            .where((part) => part.isNotEmpty)
            .join(' - '),
      ),
    AppInfoLineData(
      icon: AppIcons.phone,
      label: LocaleKeys.residentsRegistrationPhone.tr(),
      value: phone == null || phone.isEmpty
          ? LocaleKeys.residentsBackendNoPhone.tr()
          : ltrIsolate(phone),
    ),
    if (last4 != null && last4.isNotEmpty)
      AppInfoLineData(
        icon: AppIcons.idCard,
        label: LocaleKeys.residentsRegistrationNationalId.tr(),
        value: ltrIsolate('•••• $last4'),
      ),
    AppInfoLineData(
      icon: AppIcons.users,
      label: LocaleKeys.residentsBackendTenantFamily.tr(),
      value: getMembersCountText(family.length),
    ),
    if (requestedOn != null)
      AppInfoLineData(
        icon: AppIcons.clock,
        label: LocaleKeys.residentsBackendTenantRequestedOn.tr(),
        value: getDateText(requestedOn),
      ),
  ];
}

List<ResidentsDocumentEntity> getTenantRequestDocuments(
    Map<String, dynamic> summary) {
  ResidentsDocumentEntity documentOf(String key, String name, IconData icon) {
    final isAttached = summary.readStringOrNull(key) != null;
    return ResidentsDocumentEntity(
      id: key,
      icon: icon,
      name: name,
      status: isAttached
          ? LocaleKeys.residentsBackendDocAttached.tr()
          : LocaleKeys.residentsBackendDocMissing.tr(),
      isAttached: isAttached,
    );
  }

  return [
    documentOf('lease_path', LocaleKeys.residentsBackendDocLease.tr(),
        AppIcons.fileSignature),
    documentOf('id_front_path', LocaleKeys.residentsBackendDocIdFront.tr(),
        AppIcons.idCard),
    documentOf('id_back_path', LocaleKeys.residentsBackendDocIdBack.tr(),
        AppIcons.idCard),
  ];
}

List<String> getRegistrationPhotoPaths(RegistrationReviewEntity review) => [
      if (review.frontPath case final path?) path,
      if (review.backPath case final path?) path,
    ];

List<String> getRegistrationPhotoSides(RegistrationReviewEntity review) => [
      if (review.frontPath != null)
        review.idKind == 'passport'
            ? LocaleKeys.residentsBackendDocIdFront.tr()
            : LocaleKeys.residentsIdReviewFront.tr(),
      if (review.backPath != null) LocaleKeys.residentsIdReviewBack.tr(),
    ];

String getListingCategoryText(String? category) => switch (category) {
      'furniture' => LocaleKeys.residentsBackendAdCategoryFurniture.tr(),
      'home_garden' => LocaleKeys.residentsBackendAdCategoryHomeGarden.tr(),
      'kids_baby' => LocaleKeys.residentsBackendAdCategoryKidsBaby.tr(),
      'electronics' => LocaleKeys.residentsBackendAdCategoryElectronics.tr(),
      _ => LocaleKeys.residentsBackendAdCategoryOther.tr(),
    };

String getListingConditionText(String? condition) => switch (condition) {
      'new' => LocaleKeys.residentsBackendAdConditionNew.tr(),
      'like_new' => LocaleKeys.residentsBackendAdConditionLikeNew.tr(),
      'fair' => LocaleKeys.residentsBackendAdConditionFair.tr(),
      _ => LocaleKeys.residentsBackendAdConditionGood.tr(),
    };

String getListingPriceText(Map<String, dynamic> summary) {
  final piastres = summary.readIntOrNull('price_piastres');
  if (summary.readBoolOrDefault('is_free') || piastres == null) {
    return LocaleKeys.residentsBackendAdFree.tr();
  }
  return LocaleKeys.residentsBackendAdPriceAmount
      .tr(namedArgs: {'amount': ltrIsolate('${(piastres / 100).round()}')});
}

List<AppInfoLineData> getListingFacts(Map<String, dynamic> summary) {
  final reports = summary.readIntOrNull('open_reports') ?? 0;
  return [
    AppInfoLineData(
      icon: AppIcons.banknote,
      label: LocaleKeys.residentsAdPrice.tr(),
      value: getListingPriceText(summary),
    ),
    AppInfoLineData(
      icon: AppIcons.tag,
      label: LocaleKeys.residentsBackendAdCategory.tr(),
      value: getListingCategoryText(summary.readStringOrNull('category')),
    ),
    if (summary.readStringOrNull('condition') case final condition?)
      AppInfoLineData(
        icon: AppIcons.sparkles,
        label: LocaleKeys.residentsBackendAdCondition.tr(),
        value: getListingConditionText(condition),
      ),
    AppInfoLineData(
      icon: AppIcons.user,
      label: LocaleKeys.residentsBackendAdSeller.tr(),
      value: getJoinedResidentsText([
        summary.readStringOrNull('seller_name'),
        summary.readStringOrNull('unit_name'),
      ]),
    ),
    if (summary.readStringOrNull('contact') case final contact?)
      AppInfoLineData(
        icon: AppIcons.phone,
        label: LocaleKeys.residentsBackendAdContact.tr(),
        value: contact == 'whatsapp'
            ? LocaleKeys.residentsBackendAdContactWhatsapp.tr()
            : LocaleKeys.residentsBackendAdContactPhone.tr(),
      ),
    if (reports > 0)
      AppInfoLineData(
        icon: AppIcons.flag,
        label: LocaleKeys.residentsBackendAdReports.tr(),
        value: ltrIsolate('$reports'),
      ),
  ];
}

String getJoinedResidentsText(List<String?> parts) => parts
    .whereType<String>()
    .where((part) => part.trim().isNotEmpty)
    .join(' · ');
