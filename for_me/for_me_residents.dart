import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
import 'package:kmpndi_staff/core/errors/failures.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_chat_bubble.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_info_card.dart';
import 'package:kmpndi_staff/core/widgets/app_document_row.dart';
import 'package:kmpndi_staff/core/widgets/app_flag_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_multi_select_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_person_hero_card.dart';
import 'package:kmpndi_staff/core/widgets/app_photo_placeholder.dart';
import 'package:kmpndi_staff/core/widgets/app_photo_viewer_screen.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_pressable.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_reply_bar.dart';
import 'package:kmpndi_staff/core/widgets/app_round_icon_button.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_storage_photo.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_text_link.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/staff_gate_notifications_screen.dart';
import 'package:kmpndi_staff/features/gate/presentation/widgets/gate_backend/gate_resident_picker_sheet_widget.dart';
import 'package:kmpndi_staff/features/notifications/domain/usecases/get_unread_notification_count.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Residents feature needs, created on first use.
void registerResidentsFeature() {
  serviceLocator
    ..registerLazySingleton<ResidentsRemoteDataSource>(
      () => ResidentsRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<ResidentsRepository>(
      () =>
          ResidentsRepositoryImpl(serviceLocator<ResidentsRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetResidentsInbox(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetRegistrationReview(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => ApproveRegistration(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => RejectRegistration(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => RequestRegistrationInfo(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => ApproveTenantRequest(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => AskOwnerForLease(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => DecideListing(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetComplaints(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetComplaintMessages(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => PostComplaintMessage(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => CloseComplaint(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetUnits(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetVisitorRules(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetResidentProfile(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SearchCompoundResidents(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetUnitHousehold(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SetMemberPermissions(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetResidentCards(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => BlockResidentCredential(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => IssueResidentCredential(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => RestrictUnitServices(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => LiftServiceRestriction(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SuspendUnit(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => LiftUnitSuspension(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => PreviewVisitorRulesImpact(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SaveVisitorRules(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => EndUnitLease(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => DecideHouseholdMember(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetResidentDocumentsUseCase(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(() =>
        GetUnitActiveSuspensionUseCase(serviceLocator<ResidentsRepository>()));
}

class ResidentDocumentEntity {
  const ResidentDocumentEntity({
    required this.id,
    required this.kind,
    required this.hasFile,
    this.titleArabic,
    this.titleEnglish,
    this.unitName,
    this.docDate,
    this.expiryDate,
    this.reviewStatus,
    this.storagePath,
  });

  final int id;
  final String kind;
  final bool hasFile;
  final String? titleArabic;
  final String? titleEnglish;
  final String? unitName;
  final DateTime? docDate;
  final DateTime? expiryDate;
  final String? reviewStatus;
  final String? storagePath;
}

/// A row of `residents_inbox`: something waiting for resident services.
class ResidentsInboxRowEntity extends Equatable {
  const ResidentsInboxRowEntity({
    required this.kind,
    required this.id,
    this.createdAt,
    this.title,
    this.line,
    this.version,
    this.summary = const {},
  });

  /// registration, tenant_request, listing, lost_card…
  final String kind;
  final String id;
  final DateTime? createdAt;

  /// Read from the row's summary when the server sends them.
  final String? title;
  final String? line;
  final int? version;
  final Map<String, dynamic> summary;

  @override
  List<Object?> get props => [kind, id, version];
}

/// `registration_review_data` (and the request's version).
class RegistrationReviewEntity extends Equatable {
  const RegistrationReviewEntity({
    required this.id,
    required this.version,
    this.profileId,
    this.name,
    this.maskedNationalId,
    this.phone,
    this.developerMatch,
    this.otherProfilesCount = 0,
    this.idKind,
    this.frontPath,
    this.backPath,
  });

  final String id;
  final int version;
  final int? profileId;
  final String? idKind;
  final String? frontPath;
  final String? backPath;
  final String? name;
  final String? maskedNationalId;
  final String? phone;

  /// matched, not_matched or no_record.
  final String? developerMatch;
  final int otherProfilesCount;

  @override
  List<Object?> get props => [id, version, profileId];
}

/// A row of `complaints_list`.
class ComplaintRowEntity extends Equatable {
  const ComplaintRowEntity({
    required this.id,
    required this.subject,
    this.complainantProfileId,
    this.complainantName,
    this.unitName,
    this.aboutUnitName,
    this.category,
    this.status,
    this.lastMessageAt,
    this.createdAt,
  });

  final String id;
  final String subject;
  final int? complainantProfileId;
  final String? complainantName;
  final String? unitName;
  final String? aboutUnitName;
  final String? category;
  final String? status;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;

  bool get isOpen => status != 'closed';

  @override
  List<Object?> get props => [id, status, lastMessageAt, complainantProfileId];
}

/// A row of `complaint_messages`.
class ComplaintMessageEntity extends Equatable {
  const ComplaintMessageEntity({
    required this.id,
    required this.body,
    required this.isFromStaff,
    this.createdAt,
  });

  final String id;
  final String body;
  final bool isFromStaff;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id];
}

/// A row of `units_list`.
class UnitRowEntity extends Equatable {
  const UnitRowEntity({
    required this.unitId,
    required this.name,
    this.occupancy,
    this.suspended,
    this.isRestricted = false,
    this.primaryResident,
  });

  final int unitId;
  final String name;

  /// occupied, rented, vacant…
  final String? occupancy;
  final String? suspended;
  final bool isRestricted;
  final String? primaryResident;

  @override
  List<Object?> get props => [unitId, occupancy, suspended, isRestricted];
}

/// One visitor rule (`visitor_rules_summary.rules`).
class VisitorRuleEntity extends Equatable {
  const VisitorRuleEntity({
    required this.kind,
    this.allowedFrom,
    this.allowedUntil,
    this.maxWindowHours,
    this.blockedWeekdays = const [],
  });

  /// The pass kind: guest, worker, delivery…
  final String kind;

  /// Times of day as the server sends them, for example `07:00:00`.
  final String? allowedFrom;
  final String? allowedUntil;
  final int? maxWindowHours;

  /// 0 = Sunday … 6 = Saturday.
  final List<int> blockedWeekdays;

  @override
  List<Object?> get props =>
      [kind, allowedFrom, allowedUntil, maxWindowHours, blockedWeekdays];
}

class ResidentPermissionsEntity extends Equatable {
  const ResidentPermissionsEntity({
    this.visitorPasses = false,
    this.familyMembers = false,
    this.facilityBooking = false,
    this.registerCars = false,
  });

  final bool visitorPasses;
  final bool familyMembers;
  final bool facilityBooking;
  final bool registerCars;

  @override
  List<Object?> get props =>
      [visitorPasses, familyMembers, facilityBooking, registerCars];
}

class ResidentHouseholdMemberEntity extends Equatable {
  const ResidentHouseholdMemberEntity({
    required this.profileId,
    required this.name,
    this.role,
  });

  final int profileId;
  final String name;
  final String? role;

  @override
  List<Object?> get props => [profileId, name, role];
}

class ResidentRestrictionEntity extends Equatable {
  const ResidentRestrictionEntity({
    required this.id,
    this.reason,
    this.services = const [],
    this.createdAt,
  });

  final String id;
  final String? reason;
  final List<String> services;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, reason, services, createdAt];
}

class ResidentSuspensionEntity extends Equatable {
  const ResidentSuspensionEntity({
    required this.id,
    this.kind,
    this.startsOn,
    this.endsOn,
  });

  final String id;
  final String? kind;
  final String? startsOn;
  final String? endsOn;

  @override
  List<Object?> get props => [id, kind, startsOn, endsOn];
}

class ResidentMembershipEntity extends Equatable {
  const ResidentMembershipEntity({
    required this.membershipId,
    required this.compoundId,
    required this.unitId,
    required this.unitName,
    this.role,
    this.isPrimary = false,
    this.startsOn,
    this.endsOn,
    this.permissions = const ResidentPermissionsEntity(),
    this.household = const [],
    this.openDuesPiastres = 0,
    this.restrictions = const [],
    this.suspensions = const [],
  });

  final String membershipId;
  final int compoundId;
  final int unitId;
  final String unitName;
  final String? role;
  final bool isPrimary;
  final String? startsOn;
  final String? endsOn;
  final ResidentPermissionsEntity permissions;
  final List<ResidentHouseholdMemberEntity> household;
  final int openDuesPiastres;
  final List<ResidentRestrictionEntity> restrictions;
  final List<ResidentSuspensionEntity> suspensions;

  @override
  List<Object?> get props => [
        membershipId,
        compoundId,
        unitId,
        unitName,
        role,
        isPrimary,
        startsOn,
        endsOn,
        permissions,
        household,
        openDuesPiastres,
        restrictions,
        suspensions,
      ];
}

class ResidentVehicleEntity extends Equatable {
  const ResidentVehicleEntity({
    required this.id,
    required this.unitId,
    required this.plate,
    this.makeModel,
    this.status,
  });

  final String id;
  final int unitId;
  final String plate;
  final String? makeModel;
  final String? status;

  @override
  List<Object?> get props => [id, unitId, plate, makeModel, status];
}

class ResidentProfileEntity extends Equatable {
  const ResidentProfileEntity({
    required this.profileId,
    this.nameAr,
    this.nameEn,
    this.maskedNationalId,
    this.phone,
    this.isPhoneMasked = false,
    this.memberships = const [],
    this.vehicles = const [],
    this.activePasses = 0,
  });

  final int profileId;
  final String? nameAr;
  final String? nameEn;
  final String? maskedNationalId;
  final String? phone;
  final bool isPhoneMasked;
  final List<ResidentMembershipEntity> memberships;
  final List<ResidentVehicleEntity> vehicles;
  final int activePasses;

  String displayName(String languageCode) {
    if (languageCode == 'en') {
      return nameEn ?? nameAr ?? '';
    }
    return nameAr ?? nameEn ?? '';
  }

  ResidentMembershipEntity? get primaryMembership {
    if (memberships.isEmpty) return null;
    for (final membership in memberships) {
      if (membership.isPrimary) return membership;
    }
    return memberships.first;
  }

  int get totalHouseholdCount => memberships.fold<int>(
      0, (total, membership) => total + membership.household.length);

  int get totalOpenDuesPiastres => memberships.fold<int>(
      0, (total, membership) => total + membership.openDuesPiastres);

  int get totalRestrictionsCount => memberships.fold<int>(
      0, (total, membership) => total + membership.restrictions.length);

  int get totalSuspensionsCount => memberships.fold<int>(
      0, (total, membership) => total + membership.suspensions.length);

  @override
  List<Object?> get props => [
        profileId,
        nameAr,
        nameEn,
        maskedNationalId,
        phone,
        isPhoneMasked,
        memberships,
        vehicles,
        activePasses,
      ];
}

class ResidentSearchRowEntity extends Equatable {
  const ResidentSearchRowEntity({
    required this.profileId,
    required this.nameAr,
    this.nameEn,
    this.unitId = 0,
    this.unitName,
    this.role,
    this.isPrimary = false,
    this.phone,
  });

  final int profileId;
  final String nameAr;
  final String? nameEn;
  final int unitId;
  final String? unitName;
  final String? role;
  final bool isPrimary;
  final String? phone;

  String displayName(String languageCode) => languageCode == 'en'
      ? (nameEn ?? nameAr)
      : (nameAr.isNotEmpty ? nameAr : (nameEn ?? ''));

  @override
  List<Object?> get props => [profileId, unitId, nameAr, role];
}

class UnitHouseholdRowEntity extends Equatable {
  const UnitHouseholdRowEntity({
    required this.membershipId,
    required this.profileId,
    required this.name,
    this.role,
    this.relationship,
    this.memberKind,
    this.status,
    this.isPrimary = false,
    this.canManageHousehold = false,
    this.slotsUsed = 0,
    this.quota = 0,
  });

  final String membershipId;
  final int profileId;
  final String name;
  final String? role;
  final String? relationship;
  final String? memberKind;
  final String? status;
  final bool isPrimary;
  final bool canManageHousehold;
  final int slotsUsed;
  final int quota;

  @override
  List<Object?> get props => [membershipId, profileId, name, role, status];
}

class ResidentCardRowEntity extends Equatable {
  const ResidentCardRowEntity({
    required this.credentialId,
    required this.holderProfileId,
    required this.holderName,
    this.unitId = 0,
    this.unitName,
    required this.kind,
    this.serial,
    this.status,
    this.blockReason,
    this.blockedAt,
    this.issuedAt,
    this.lastUsedAt,
    this.pickupAtDesk = false,
    this.version = 0,
  });

  final String credentialId;
  final int holderProfileId;
  final String holderName;
  final int unitId;
  final String? unitName;
  final String kind;
  final String? serial;
  final String? status;
  final String? blockReason;
  final DateTime? blockedAt;
  final DateTime? issuedAt;
  final DateTime? lastUsedAt;
  final bool pickupAtDesk;
  final int version;

  @override
  List<Object?> get props => [credentialId, status, version];
}

class VisitorRulesImpactEntity extends Equatable {
  const VisitorRulesImpactEntity({
    this.affectedPasses = 0,
    this.ownersToNotify = 0,
    this.examples = const [],
  });

  final int affectedPasses;
  final int ownersToNotify;
  final List<String> examples;

  @override
  List<Object?> get props => [affectedPasses, ownersToNotify, examples];
}

class ResidentsCardEntity {
  const ResidentsCardEntity(
      {required this.id,
      required this.icon,
      required this.residentName,
      required this.line});

  final String id;
  final IconData icon;
  final String residentName;
  final String line;
}

class ResidentsChatMessageEntity {
  const ResidentsChatMessageEntity(
      {required this.text, required this.time, required this.isFromStaff});

  final String text;
  final String time;
  final bool isFromStaff;
}

class ResidentsComplaintEntity {
  const ResidentsComplaintEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.from,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String title;
  final String from;
  final String time;
}

class ResidentsDocumentEntity {
  const ResidentsDocumentEntity({
    required this.icon,
    required this.name,
    required this.status,
    required this.isAttached,
    this.id = '',
  });

  final IconData icon;
  final String name;
  final String status;
  final bool isAttached;
  final String id;
}

class ResidentsInboxCategoryEntity {
  const ResidentsInboxCategoryEntity({
    required this.kind,
    required this.icon,
    required this.title,
    required this.count,
  });

  final String kind;
  final IconData icon;
  final String title;
  final int count;
}

class ResidentsInboxItemEntity {
  const ResidentsInboxItemEntity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
  });

  final String id;
  final ResidentsInboxKind kind;
  final IconData icon;
  final String title;
  final String line;
  final String time;
}

enum ResidentsInboxKind { registration, classifiedAd, lostCard, tenantRequest }

class ResidentsPermissionEntity {
  const ResidentsPermissionEntity(
      {required this.title, required this.line, required this.isAllowed});

  final String title;
  final String line;
  final bool isAllowed;
}

class ResidentsPersonEntity {
  const ResidentsPersonEntity(
      {required this.id,
      required this.letter,
      required this.name,
      required this.line});

  final String id;
  final String letter;
  final String name;
  final String line;
}

class ResidentsRuleEntity {
  const ResidentsRuleEntity(
      {required this.id,
      required this.icon,
      required this.title,
      required this.line});

  final String id;
  final IconData icon;
  final String title;
  final String line;
}

class ResidentsUnitEntity {
  const ResidentsUnitEntity(
      {required this.id,
      required this.icon,
      required this.name,
      required this.line});

  final String id;
  final IconData icon;
  final String name;
  final String line;
}

class UnitSuspensionEntity {
  const UnitSuspensionEntity({
    required this.id,
    required this.kind,
    this.startsOn,
    this.endsOn,
  });

  final String id;
  final String kind;
  final DateTime? startsOn;
  final DateTime? endsOn;
}

abstract interface class ResidentsRepository {
  /// residents_inbox.
  ResultFuture<List<ResidentsInboxRowEntity>> getInbox(int compoundId);

  /// registration_review_data.
  ResultFuture<RegistrationReviewEntity> getRegistrationReview(
      String registrationId);

  /// approve_registration_id with every field matched.
  ResultVoid approveRegistration(
      {required String registrationId, required int version});

  /// reject_registration: blurry, expired or mismatch.
  ResultVoid rejectRegistration(
      {required String registrationId,
      required String reasonCode,
      required String message,
      required int version});

  /// request_registration_info.
  ResultVoid requestRegistrationInfo(
      {required String registrationId,
      required String message,
      required int version});

  /// approve_tenant_request.
  ResultVoid approveTenantRequest(
      {required String requestId, required int version});

  /// ask_owner_for_lease.
  ResultVoid askOwnerForLease(
      {required String requestId, required int version});

  /// decide_listing: publish or reject with a reason.
  ResultVoid decideListing(
      {required String listingId, required bool publish, String? reason});

  /// complaints_list: open or closed.
  ResultFuture<List<ComplaintRowEntity>> getComplaints(
      {required int compoundId, required String status});

  /// complaint_messages in order.
  ResultFuture<List<ComplaintMessageEntity>> getComplaintMessages(
      String complaintId);

  /// post_complaint_message.
  ResultVoid postComplaintMessage(
      {required String complaintId, required String body});

  /// close_complaint with a final message.
  ResultVoid closeComplaint(
      {required String complaintId, required String closingMessage});

  /// units_list: occupied, rented, vacant, suspended or all.
  ResultFuture<List<UnitRowEntity>> getUnits(
      {required int compoundId, String? filter});

  /// visitor_rules_summary: the rule of each pass kind.
  ResultFuture<List<VisitorRuleEntity>> getVisitorRules(int compoundId);

  /// resident_profile: resident details, memberships, vehicles and active passes.
  ResultFuture<ResidentProfileEntity> getResidentProfile(int profileId);

  /// search_residents for resident services.
  ResultFuture<List<ResidentSearchRowEntity>> searchResidents(
      {required int compoundId, required String query});

  /// household(p_unit_id).
  ResultFuture<List<UnitHouseholdRowEntity>> getUnitHousehold(int unitId);

  /// set_member_permissions.
  ResultVoid setMemberPermissions(
      {required String membershipId,
      required bool visitorPasses,
      required bool familyMembers,
      required bool facilityBooking,
      required bool registerCars});

  /// cards_list: active, lost_reports or blocked.
  ResultFuture<List<ResidentCardRowEntity>> getCards(
      {required int compoundId, required String filter});

  /// block_credential.
  ResultVoid blockCredential(
      {required String credentialId,
      required String reason,
      required bool replacement});

  /// issue_credential.
  ResultVoid issueCredential(
      {required String membershipId, required String kind, String? serial});

  /// restrict_services.
  ResultVoid restrictServices(
      {required int unitId,
      required String reason,
      required List<String> services,
      String? note});

  /// lift_restriction.
  ResultVoid liftRestriction(String restrictionId);

  /// suspend_unit.
  ResultVoid suspendUnit(
      {required int unitId,
      required String kind,
      required String startsOn,
      String? endsOn});

  /// lift_unit_suspension.
  ResultVoid liftUnitSuspension(String suspensionId);

  /// visitor_rules_impact.
  ResultFuture<VisitorRulesImpactEntity> previewVisitorRulesImpact(
      {required int compoundId, required Map<String, dynamic> change});

  /// save_visitor_rules.
  ResultVoid saveVisitorRules(
      {required int compoundId,
      required Map<String, dynamic> change,
      required int expectedImpact});

  /// end_lease.
  ResultVoid endLease(
      {required String membershipId,
      required String endsOn,
      required bool ownerMovesIn});

  /// decide_household_member.
  ResultVoid decideHouseholdMember(
      {required String invitationId, required bool approve, String? reason});

  ResultFuture<List<ResidentDocumentEntity>> getResidentDocuments(
      int profileId);

  ResultFuture<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId);
}

class ApproveRegistrationParams extends Equatable {
  const ApproveRegistrationParams({
    required this.registrationId,
    required this.version,
  });

  final String registrationId;
  final int version;

  @override
  List<Object?> get props => [registrationId, version];
}

/// approve_registration_id with every field matched.
class ApproveRegistration extends UseCase<void, ApproveRegistrationParams> {
  const ApproveRegistration(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(ApproveRegistrationParams params) =>
      _repository.approveRegistration(
          registrationId: params.registrationId, version: params.version);
}

class ApproveTenantRequestParams extends Equatable {
  const ApproveTenantRequestParams({
    required this.requestId,
    required this.version,
  });

  final String requestId;
  final int version;

  @override
  List<Object?> get props => [requestId, version];
}

/// approve_tenant_request.
class ApproveTenantRequest extends UseCase<void, ApproveTenantRequestParams> {
  const ApproveTenantRequest(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(ApproveTenantRequestParams params) =>
      _repository.approveTenantRequest(
          requestId: params.requestId, version: params.version);
}

class AskOwnerForLeaseParams extends Equatable {
  const AskOwnerForLeaseParams({
    required this.requestId,
    required this.version,
  });

  final String requestId;
  final int version;

  @override
  List<Object?> get props => [requestId, version];
}

/// ask_owner_for_lease.
class AskOwnerForLease extends UseCase<void, AskOwnerForLeaseParams> {
  const AskOwnerForLease(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(AskOwnerForLeaseParams params) => _repository
      .askOwnerForLease(requestId: params.requestId, version: params.version);
}

class BlockResidentCredentialParams extends Equatable {
  const BlockResidentCredentialParams({
    required this.credentialId,
    required this.reason,
    required this.replacement,
  });

  final String credentialId;
  final String reason;
  final bool replacement;

  @override
  List<Object?> get props => [credentialId, reason, replacement];
}

/// block_credential.
class BlockResidentCredential
    extends UseCase<void, BlockResidentCredentialParams> {
  const BlockResidentCredential(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(BlockResidentCredentialParams params) =>
      _repository.blockCredential(
          credentialId: params.credentialId,
          reason: params.reason,
          replacement: params.replacement);
}

class CloseComplaintParams extends Equatable {
  const CloseComplaintParams({
    required this.complaintId,
    required this.closingMessage,
  });

  final String complaintId;
  final String closingMessage;

  @override
  List<Object?> get props => [complaintId, closingMessage];
}

/// close_complaint with a final message.
class CloseComplaint extends UseCase<void, CloseComplaintParams> {
  const CloseComplaint(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(CloseComplaintParams params) => _repository.closeComplaint(
      complaintId: params.complaintId, closingMessage: params.closingMessage);
}

class DecideHouseholdMemberParams extends Equatable {
  const DecideHouseholdMemberParams({
    required this.invitationId,
    required this.approve,
    this.reason,
  });

  final String invitationId;
  final bool approve;
  final String? reason;

  @override
  List<Object?> get props => [invitationId, approve, reason];
}

/// decide_household_member.
class DecideHouseholdMember extends UseCase<void, DecideHouseholdMemberParams> {
  const DecideHouseholdMember(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(DecideHouseholdMemberParams params) =>
      _repository.decideHouseholdMember(
          invitationId: params.invitationId,
          approve: params.approve,
          reason: params.reason);
}

class DecideListingParams extends Equatable {
  const DecideListingParams({
    required this.listingId,
    required this.publish,
    this.reason,
  });

  final String listingId;
  final bool publish;
  final String? reason;

  @override
  List<Object?> get props => [listingId, publish, reason];
}

/// decide_listing: publish or reject with a reason.
class DecideListing extends UseCase<void, DecideListingParams> {
  const DecideListing(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(DecideListingParams params) => _repository.decideListing(
      listingId: params.listingId,
      publish: params.publish,
      reason: params.reason);
}

class EndUnitLeaseParams extends Equatable {
  const EndUnitLeaseParams({
    required this.membershipId,
    required this.endsOn,
    required this.ownerMovesIn,
  });

  final String membershipId;
  final String endsOn;
  final bool ownerMovesIn;

  @override
  List<Object?> get props => [membershipId, endsOn, ownerMovesIn];
}

/// end_lease.
class EndUnitLease extends UseCase<void, EndUnitLeaseParams> {
  const EndUnitLease(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(EndUnitLeaseParams params) => _repository.endLease(
      membershipId: params.membershipId,
      endsOn: params.endsOn,
      ownerMovesIn: params.ownerMovesIn);
}

/// complaint_messages in order.
class GetComplaintMessages
    extends UseCase<List<ComplaintMessageEntity>, String> {
  const GetComplaintMessages(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ComplaintMessageEntity>> call(String params) =>
      _repository.getComplaintMessages(params);
}

class GetComplaintsParams extends Equatable {
  const GetComplaintsParams({
    required this.compoundId,
    required this.status,
  });

  final int compoundId;
  final String status;

  @override
  List<Object?> get props => [compoundId, status];
}

/// complaints_list: open or closed.
class GetComplaints
    extends UseCase<List<ComplaintRowEntity>, GetComplaintsParams> {
  const GetComplaints(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ComplaintRowEntity>> call(GetComplaintsParams params) =>
      _repository.getComplaints(
          compoundId: params.compoundId, status: params.status);
}

/// registration_review_data.
class GetRegistrationReview extends UseCase<RegistrationReviewEntity, String> {
  const GetRegistrationReview(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<RegistrationReviewEntity> call(String params) =>
      _repository.getRegistrationReview(params);
}

class GetResidentCardsParams extends Equatable {
  const GetResidentCardsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final String filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// cards_list: active, lost_reports or blocked.
class GetResidentCards
    extends UseCase<List<ResidentCardRowEntity>, GetResidentCardsParams> {
  const GetResidentCards(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ResidentCardRowEntity>> call(
          GetResidentCardsParams params) =>
      _repository.getCards(
          compoundId: params.compoundId, filter: params.filter);
}

class GetResidentDocumentsUseCase
    extends UseCase<List<ResidentDocumentEntity>, int> {
  const GetResidentDocumentsUseCase(this.residentsRepository);

  final ResidentsRepository residentsRepository;

  @override
  ResultFuture<List<ResidentDocumentEntity>> call(int profileId) =>
      residentsRepository.getResidentDocuments(profileId);
}

/// resident_profile: resident details, memberships, vehicles and active passes.
class GetResidentProfile extends UseCase<ResidentProfileEntity, int> {
  const GetResidentProfile(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<ResidentProfileEntity> call(int params) =>
      _repository.getResidentProfile(params);
}

/// residents_inbox.
class GetResidentsInbox extends UseCase<List<ResidentsInboxRowEntity>, int> {
  const GetResidentsInbox(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ResidentsInboxRowEntity>> call(int params) =>
      _repository.getInbox(params);
}

class GetUnitActiveSuspensionUseCase
    extends UseCase<UnitSuspensionEntity?, int> {
  const GetUnitActiveSuspensionUseCase(this.residentsRepository);

  final ResidentsRepository residentsRepository;

  @override
  ResultFuture<UnitSuspensionEntity?> call(int unitId) =>
      residentsRepository.getUnitActiveSuspension(unitId);
}

/// household(p_unit_id).
class GetUnitHousehold extends UseCase<List<UnitHouseholdRowEntity>, int> {
  const GetUnitHousehold(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<UnitHouseholdRowEntity>> call(int params) =>
      _repository.getUnitHousehold(params);
}

class GetUnitsParams extends Equatable {
  const GetUnitsParams({
    required this.compoundId,
    this.filter,
  });

  final int compoundId;
  final String? filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// units_list: occupied, rented, vacant, suspended or all.
class GetUnits extends UseCase<List<UnitRowEntity>, GetUnitsParams> {
  const GetUnits(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<UnitRowEntity>> call(GetUnitsParams params) => _repository
      .getUnits(compoundId: params.compoundId, filter: params.filter);
}

/// visitor_rules_summary: the rule of each pass kind.
class GetVisitorRules extends UseCase<List<VisitorRuleEntity>, int> {
  const GetVisitorRules(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<VisitorRuleEntity>> call(int params) =>
      _repository.getVisitorRules(params);
}

class IssueResidentCredentialParams extends Equatable {
  const IssueResidentCredentialParams({
    required this.membershipId,
    required this.kind,
    this.serial,
  });

  final String membershipId;
  final String kind;
  final String? serial;

  @override
  List<Object?> get props => [membershipId, kind, serial];
}

/// issue_credential.
class IssueResidentCredential
    extends UseCase<void, IssueResidentCredentialParams> {
  const IssueResidentCredential(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(IssueResidentCredentialParams params) =>
      _repository.issueCredential(
          membershipId: params.membershipId,
          kind: params.kind,
          serial: params.serial);
}

/// lift_restriction.
class LiftServiceRestriction extends UseCase<void, String> {
  const LiftServiceRestriction(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(String params) => _repository.liftRestriction(params);
}

/// lift_unit_suspension.
class LiftUnitSuspension extends UseCase<void, String> {
  const LiftUnitSuspension(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(String params) => _repository.liftUnitSuspension(params);
}

class PostComplaintMessageParams extends Equatable {
  const PostComplaintMessageParams({
    required this.complaintId,
    required this.body,
  });

  final String complaintId;
  final String body;

  @override
  List<Object?> get props => [complaintId, body];
}

/// post_complaint_message.
class PostComplaintMessage extends UseCase<void, PostComplaintMessageParams> {
  const PostComplaintMessage(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(PostComplaintMessageParams params) => _repository
      .postComplaintMessage(complaintId: params.complaintId, body: params.body);
}

class PreviewVisitorRulesImpactParams extends Equatable {
  const PreviewVisitorRulesImpactParams({
    required this.compoundId,
    required this.change,
  });

  final int compoundId;
  final Map<String, dynamic> change;

  @override
  List<Object?> get props => [compoundId, change];
}

/// visitor_rules_impact.
class PreviewVisitorRulesImpact
    extends UseCase<VisitorRulesImpactEntity, PreviewVisitorRulesImpactParams> {
  const PreviewVisitorRulesImpact(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<VisitorRulesImpactEntity> call(
          PreviewVisitorRulesImpactParams params) =>
      _repository.previewVisitorRulesImpact(
          compoundId: params.compoundId, change: params.change);
}

class RejectRegistrationParams extends Equatable {
  const RejectRegistrationParams({
    required this.registrationId,
    required this.reasonCode,
    required this.message,
    required this.version,
  });

  final String registrationId;
  final String reasonCode;
  final String message;
  final int version;

  @override
  List<Object?> get props => [registrationId, reasonCode, message, version];
}

/// reject_registration: blurry, expired or mismatch.
class RejectRegistration extends UseCase<void, RejectRegistrationParams> {
  const RejectRegistration(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(RejectRegistrationParams params) =>
      _repository.rejectRegistration(
          registrationId: params.registrationId,
          reasonCode: params.reasonCode,
          message: params.message,
          version: params.version);
}

class RequestRegistrationInfoParams extends Equatable {
  const RequestRegistrationInfoParams({
    required this.registrationId,
    required this.message,
    required this.version,
  });

  final String registrationId;
  final String message;
  final int version;

  @override
  List<Object?> get props => [registrationId, message, version];
}

/// request_registration_info.
class RequestRegistrationInfo
    extends UseCase<void, RequestRegistrationInfoParams> {
  const RequestRegistrationInfo(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(RequestRegistrationInfoParams params) =>
      _repository.requestRegistrationInfo(
          registrationId: params.registrationId,
          message: params.message,
          version: params.version);
}

class RestrictUnitServicesParams extends Equatable {
  const RestrictUnitServicesParams({
    required this.unitId,
    required this.reason,
    required this.services,
    this.note,
  });

  final int unitId;
  final String reason;
  final List<String> services;
  final String? note;

  @override
  List<Object?> get props => [unitId, reason, services, note];
}

/// restrict_services.
class RestrictUnitServices extends UseCase<void, RestrictUnitServicesParams> {
  const RestrictUnitServices(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(RestrictUnitServicesParams params) =>
      _repository.restrictServices(
          unitId: params.unitId,
          reason: params.reason,
          services: params.services,
          note: params.note);
}

class SaveVisitorRulesParams extends Equatable {
  const SaveVisitorRulesParams({
    required this.compoundId,
    required this.change,
    required this.expectedImpact,
  });

  final int compoundId;
  final Map<String, dynamic> change;
  final int expectedImpact;

  @override
  List<Object?> get props => [compoundId, change, expectedImpact];
}

/// save_visitor_rules.
class SaveVisitorRules extends UseCase<void, SaveVisitorRulesParams> {
  const SaveVisitorRules(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(SaveVisitorRulesParams params) =>
      _repository.saveVisitorRules(
          compoundId: params.compoundId,
          change: params.change,
          expectedImpact: params.expectedImpact);
}

class SearchCompoundResidentsParams extends Equatable {
  const SearchCompoundResidentsParams({
    required this.compoundId,
    required this.query,
  });

  final int compoundId;
  final String query;

  @override
  List<Object?> get props => [compoundId, query];
}

/// search_residents for resident services.
class SearchCompoundResidents extends UseCase<List<ResidentSearchRowEntity>,
    SearchCompoundResidentsParams> {
  const SearchCompoundResidents(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ResidentSearchRowEntity>> call(
          SearchCompoundResidentsParams params) =>
      _repository.searchResidents(
          compoundId: params.compoundId, query: params.query);
}

class SetMemberPermissionsParams extends Equatable {
  const SetMemberPermissionsParams({
    required this.membershipId,
    required this.visitorPasses,
    required this.familyMembers,
    required this.facilityBooking,
    required this.registerCars,
  });

  final String membershipId;
  final bool visitorPasses;
  final bool familyMembers;
  final bool facilityBooking;
  final bool registerCars;

  @override
  List<Object?> get props => [
        membershipId,
        visitorPasses,
        familyMembers,
        facilityBooking,
        registerCars
      ];
}

/// set_member_permissions.
class SetMemberPermissions extends UseCase<void, SetMemberPermissionsParams> {
  const SetMemberPermissions(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(SetMemberPermissionsParams params) =>
      _repository.setMemberPermissions(
          membershipId: params.membershipId,
          visitorPasses: params.visitorPasses,
          familyMembers: params.familyMembers,
          facilityBooking: params.facilityBooking,
          registerCars: params.registerCars);
}

class SuspendUnitParams extends Equatable {
  const SuspendUnitParams({
    required this.unitId,
    required this.kind,
    required this.startsOn,
    this.endsOn,
  });

  final int unitId;
  final String kind;
  final String startsOn;
  final String? endsOn;

  @override
  List<Object?> get props => [unitId, kind, startsOn, endsOn];
}

/// suspend_unit.
class SuspendUnit extends UseCase<void, SuspendUnitParams> {
  const SuspendUnit(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(SuspendUnitParams params) => _repository.suspendUnit(
      unitId: params.unitId,
      kind: params.kind,
      startsOn: params.startsOn,
      endsOn: params.endsOn);
}

/// Calls of the Residents feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class ResidentsRemoteDataSource {
  Future<List<ResidentsInboxRowEntity>> getInbox(int compoundId);

  Future<RegistrationReviewEntity> getRegistrationReview(String registrationId);

  Future<void> approveRegistration(
      {required String registrationId, required int version});

  Future<void> rejectRegistration(
      {required String registrationId,
      required String reasonCode,
      required String message,
      required int version});

  Future<void> requestRegistrationInfo(
      {required String registrationId,
      required String message,
      required int version});

  Future<void> approveTenantRequest(
      {required String requestId, required int version});

  Future<void> askOwnerForLease(
      {required String requestId, required int version});

  Future<void> decideListing(
      {required String listingId, required bool publish, String? reason});

  Future<List<ComplaintRowEntity>> getComplaints(
      {required int compoundId, required String status});

  Future<List<ComplaintMessageEntity>> getComplaintMessages(String complaintId);

  Future<void> postComplaintMessage(
      {required String complaintId, required String body});

  Future<void> closeComplaint(
      {required String complaintId, required String closingMessage});

  Future<List<UnitRowEntity>> getUnits(
      {required int compoundId, String? filter});

  Future<List<VisitorRuleEntity>> getVisitorRules(int compoundId);

  Future<ResidentProfileEntity> getResidentProfile(int profileId);

  Future<List<ResidentSearchRowEntity>> searchResidents(
      {required int compoundId, required String query});

  Future<List<UnitHouseholdRowEntity>> getUnitHousehold(int unitId);

  Future<void> setMemberPermissions(
      {required String membershipId,
      required bool visitorPasses,
      required bool familyMembers,
      required bool facilityBooking,
      required bool registerCars});

  Future<List<ResidentCardRowEntity>> getCards(
      {required int compoundId, required String filter});

  Future<void> blockCredential(
      {required String credentialId,
      required String reason,
      required bool replacement});

  Future<void> issueCredential(
      {required String membershipId, required String kind, String? serial});

  Future<void> restrictServices(
      {required int unitId,
      required String reason,
      required List<String> services,
      String? note});

  Future<void> liftRestriction(String restrictionId);

  Future<void> suspendUnit(
      {required int unitId,
      required String kind,
      required String startsOn,
      String? endsOn});

  Future<void> liftUnitSuspension(String suspensionId);

  Future<VisitorRulesImpactEntity> previewVisitorRulesImpact(
      {required int compoundId, required Map<String, dynamic> change});

  Future<void> saveVisitorRules(
      {required int compoundId,
      required Map<String, dynamic> change,
      required int expectedImpact});

  Future<void> endLease(
      {required String membershipId,
      required String endsOn,
      required bool ownerMovesIn});

  Future<void> decideHouseholdMember(
      {required String invitationId, required bool approve, String? reason});

  Future<List<ResidentDocumentEntity>> getResidentDocuments(int profileId);

  Future<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId);
}

/// Sections W2-02 to W2-07 and W4-07 of the API guide (resident services).
class ResidentsRemoteDataSourceImpl implements ResidentsRemoteDataSource {
  ResidentsRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<List<ResidentsInboxRowEntity>> getInbox(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'residents_inbox',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        () {
          final summary =
              row.readMapOrNull('summary') ?? const <String, dynamic>{};
          return ResidentsInboxRowEntity(
            kind: row.readStringOrDefault('kind'),
            id: row.readStringOrDefault('id'),
            createdAt: row.readLocalDateTimeOrNull('created_at'),
            // The summary holds ids, not names: a listing has a title and
            // a complaint a subject; the others show their kind.
            title: summary.readStringOrNull('title') ??
                summary.readStringOrNull('subject'),
            line: summary.readStringOrNull('relationship') ??
                summary.readStringOrNull('category'),
            version: summary.readIntOrNull('version'),
            summary: summary,
          );
        }(),
    ];
  }

  @override
  Future<RegistrationReviewEntity> getRegistrationReview(
    String registrationId,
  ) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'registration_review_data',
          {'p_id': registrationId},
        ) ??
        const <String, dynamic>{};
    return RegistrationReviewEntity(
      id: registrationId,
      version: json.readIntOrNull('version') ?? 0,
      profileId: json.readIntOrNull('profile_id'),
      name:
          json.readStringOrNull('name_ar') ?? json.readStringOrNull('name_en'),
      maskedNationalId: json.readStringOrNull('masked_national_id'),
      phone: json.readStringOrNull('phone'),
      developerMatch: json.readStringOrNull('developer_record'),
      otherProfilesCount: json.readIntOrNull('same_id_other_profiles') ?? 0,
      idKind: json.readStringOrNull('id_kind'),
      frontPath: json.readStringOrNull('front_path'),
      backPath: json.readStringOrNull('back_path'),
    );
  }

  @override
  Future<void> approveRegistration({
    required String registrationId,
    required int version,
  }) =>
      _rpc.callRpcFunction('approve_registration_id', {
        'p_id': registrationId,
        'p_field_review': {'name': 'matched', 'number': 'matched'},
        'p_expected_version': version,
      });

  @override
  Future<void> rejectRegistration({
    required String registrationId,
    required String reasonCode,
    required String message,
    required int version,
  }) =>
      _rpc.callRpcFunction('reject_registration', {
        'p_id': registrationId,
        'p_reason_code': reasonCode,
        'p_message': message.trim(),
        'p_expected_version': version,
      });

  @override
  Future<void> requestRegistrationInfo({
    required String registrationId,
    required String message,
    required int version,
  }) =>
      _rpc.callRpcFunction('request_registration_info', {
        'p_id': registrationId,
        'p_message': message.trim(),
        'p_expected_version': version,
      });

  @override
  Future<void> approveTenantRequest({
    required String requestId,
    required int version,
  }) =>
      _rpc.callRpcFunction('approve_tenant_request', {
        'p_id': requestId,
        'p_expected_version': version,
      });

  @override
  Future<void> askOwnerForLease({
    required String requestId,
    required int version,
  }) =>
      _rpc.callRpcFunction('ask_owner_for_lease', {
        'p_id': requestId,
        'p_expected_version': version,
      });

  @override
  Future<void> decideListing({
    required String listingId,
    required bool publish,
    String? reason,
  }) =>
      _rpc.callRpcFunction('decide_listing', {
        'p_id': listingId,
        'p_publish': publish,
        'p_reason': reason,
      });

  @override
  Future<List<ComplaintRowEntity>> getComplaints({
    required int compoundId,
    required String status,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('complaints_list', {
      'p_compound_id': compoundId,
      'p_status': status,
    });
    return [
      for (final row in rows)
        ComplaintRowEntity(
          id: row.readStringOrDefault('id'),
          subject: row.readStringOrDefault('subject'),
          complainantProfileId: row.readIntOrNull('complainant_profile_id'),
          complainantName: row.readStringOrNull('complainant_name'),
          unitName: row.readStringOrNull('unit_name'),
          aboutUnitName: row.readStringOrNull('about_unit_name'),
          category: row.readStringOrNull('category'),
          status: row.readStringOrNull('status'),
          lastMessageAt: row.readLocalDateTimeOrNull('last_message_at'),
          createdAt: row.readLocalDateTimeOrNull('created_at'),
        ),
    ];
  }

  @override
  Future<List<ComplaintMessageEntity>> getComplaintMessages(
    String complaintId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'complaint_messages',
      {'p_complaint_id': complaintId},
    );
    return [
      for (final row in rows)
        ComplaintMessageEntity(
          id: row.readStringOrDefault('id'),
          body: row.readStringOrDefault('body'),
          isFromStaff: row.readStringOrNull('author_side') == 'staff',
          createdAt: row.readLocalDateTimeOrNull('created_at'),
        ),
    ];
  }

  @override
  Future<void> postComplaintMessage({
    required String complaintId,
    required String body,
  }) =>
      _rpc.callRpcFunction('post_complaint_message', {
        'p_id': const Uuid().v7(),
        'p_complaint_id': complaintId,
        'p_body': body.trim(),
      });

  @override
  Future<void> closeComplaint({
    required String complaintId,
    required String closingMessage,
  }) =>
      _rpc.callRpcFunction('close_complaint', {
        'p_complaint_id': complaintId,
        'p_closing_message': closingMessage.trim(),
      });

  @override
  Future<List<UnitRowEntity>> getUnits({
    required int compoundId,
    String? filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('units_list', {
      'p_compound_id': compoundId,
      'p_filter': filter,
    });
    return [
      for (final row in rows)
        UnitRowEntity(
          unitId: row.readIntOrNull('unit_id') ?? 0,
          name: row.readStringOrDefault('name'),
          occupancy: row.readStringOrNull('occupancy'),
          suspended: row.readStringOrNull('suspended'),
          isRestricted: row.readBoolOrDefault('restricted'),
          primaryResident: row.readStringOrNull('primary_resident'),
        ),
    ];
  }

  /// visitor_rules_summary: {rules: [{kind, allowed_from, allowed_until,
  /// max_window_hours, blocked_weekdays}], blocked_days: [...]}.
  @override
  Future<List<VisitorRuleEntity>> getVisitorRules(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'visitor_rules_summary',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return [
      for (final rule in json.readListOfMaps('rules'))
        VisitorRuleEntity(
          kind: rule.readStringOrDefault('kind'),
          allowedFrom: rule.readStringOrNull('allowed_from'),
          allowedUntil: rule.readStringOrNull('allowed_until'),
          maxWindowHours: rule.readIntOrNull('max_window_hours'),
          blockedWeekdays: [
            for (final day in rule.readListOfStrings('blocked_weekdays'))
              if (int.tryParse(day) case final weekday?) weekday,
          ],
        ),
    ];
  }

  @override
  Future<ResidentProfileEntity> getResidentProfile(int profileId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'resident_profile',
          {'p_profile_id': profileId},
        ) ??
        const <String, dynamic>{};
    return ResidentProfileEntity(
      profileId: json.readIntOrNull('profile_id') ?? profileId,
      nameAr: json.readStringOrNull('name_ar'),
      nameEn: json.readStringOrNull('name_en'),
      maskedNationalId: json.readStringOrNull('masked_national_id'),
      phone: json.readStringOrNull('phone'),
      isPhoneMasked: json.readBoolOrDefault('phone_masked'),
      memberships: [
        for (final membership in json.readListOfMaps('memberships'))
          () {
            final permissions = membership.readMapOrNull('permissions') ??
                const <String, dynamic>{};
            return ResidentMembershipEntity(
              membershipId: membership.readStringOrDefault('membership_id'),
              compoundId: membership.readIntOrNull('compound_id') ?? 0,
              unitId: membership.readIntOrNull('unit_id') ?? 0,
              unitName: membership.readStringOrDefault('unit_name'),
              role: membership.readStringOrNull('role'),
              isPrimary: membership.readBoolOrDefault('is_primary'),
              startsOn: membership.readStringOrNull('starts_on'),
              endsOn: membership.readStringOrNull('ends_on'),
              permissions: ResidentPermissionsEntity(
                visitorPasses: permissions.readBoolOrDefault('visitor_passes'),
                familyMembers: permissions.readBoolOrDefault('family_members'),
                facilityBooking:
                    permissions.readBoolOrDefault('facility_booking'),
                registerCars: permissions.readBoolOrDefault('register_cars'),
              ),
              household: [
                for (final member in membership.readListOfMaps('household'))
                  ResidentHouseholdMemberEntity(
                    profileId: member.readIntOrNull('profile_id') ?? 0,
                    name: member.readStringOrDefault('name'),
                    role: member.readStringOrNull('role'),
                  ),
              ],
              openDuesPiastres:
                  membership.readIntOrNull('open_dues_piastres') ?? 0,
              restrictions: [
                for (final restriction
                    in membership.readListOfMaps('restrictions'))
                  ResidentRestrictionEntity(
                    id: restriction.readStringOrDefault('id'),
                    reason: restriction.readStringOrNull('reason'),
                    services: restriction.readListOfStrings('services'),
                    createdAt:
                        restriction.readLocalDateTimeOrNull('created_at'),
                  ),
              ],
              suspensions: [
                for (final suspension
                    in membership.readListOfMaps('suspensions'))
                  ResidentSuspensionEntity(
                    id: suspension.readStringOrDefault('id'),
                    kind: suspension.readStringOrNull('kind'),
                    startsOn: suspension.readStringOrNull('starts_on'),
                    endsOn: suspension.readStringOrNull('ends_on'),
                  ),
              ],
            );
          }(),
      ],
      vehicles: [
        for (final vehicle in json.readListOfMaps('vehicles'))
          ResidentVehicleEntity(
            id: vehicle.readStringOrDefault('id'),
            unitId: vehicle.readIntOrNull('unit_id') ?? 0,
            plate: vehicle.readStringOrDefault('plate'),
            makeModel: vehicle.readStringOrNull('make_model'),
            status: vehicle.readStringOrNull('status'),
          ),
      ],
      activePasses: json.readIntOrNull('active_passes') ?? 0,
    );
  }

  @override
  Future<List<ResidentSearchRowEntity>> searchResidents({
    required int compoundId,
    required String query,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('search_residents', {
      'p_compound_id': compoundId,
      'p_query': query.trim(),
    });
    return [
      for (final row in rows)
        ResidentSearchRowEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          nameAr: row.readStringOrDefault('name'),
          nameEn: row.readStringOrNull('name_e'),
          unitId: row.readIntOrNull('unit_id') ?? 0,
          unitName: row.readStringOrNull('unit_name'),
          role: row.readStringOrNull('role'),
          isPrimary: row.readBoolOrDefault('is_primary'),
          phone: row.readStringOrNull('phone'),
        ),
    ];
  }

  @override
  Future<List<UnitHouseholdRowEntity>> getUnitHousehold(int unitId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'household',
      {'p_unit_id': unitId},
    );
    return [
      for (final row in rows)
        UnitHouseholdRowEntity(
          membershipId: row.readStringOrDefault('membership_id'),
          profileId: row.readIntOrNull('profile_id') ?? 0,
          name: row.readStringOrDefault('name'),
          role: row.readStringOrNull('role'),
          relationship: row.readStringOrNull('relationship'),
          memberKind: row.readStringOrNull('member_kind'),
          status: row.readStringOrNull('status'),
          isPrimary: row.readBoolOrDefault('is_primary'),
          canManageHousehold: row.readBoolOrDefault('can_manage_household'),
          slotsUsed: row.readIntOrNull('slots_used') ?? 0,
          quota: row.readIntOrNull('quota') ?? 0,
        ),
    ];
  }

  @override
  Future<void> setMemberPermissions({
    required String membershipId,
    required bool visitorPasses,
    required bool familyMembers,
    required bool facilityBooking,
    required bool registerCars,
  }) =>
      _rpc.callRpcFunction('set_member_permissions', {
        'p_membership_id': membershipId,
        'p_visitor_passes': visitorPasses,
        'p_family_members': familyMembers,
        'p_facility_booking': facilityBooking,
        'p_register_cars': registerCars,
      });

  @override
  Future<List<ResidentCardRowEntity>> getCards({
    required int compoundId,
    required String filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('cards_list', {
      'p_compound_id': compoundId,
      'p_filter': filter,
    });
    return [
      for (final row in rows)
        ResidentCardRowEntity(
          credentialId: row.readStringOrDefault('credential_id'),
          holderProfileId: row.readIntOrNull('holder_profile_id') ?? 0,
          holderName: row.readStringOrDefault('holder_name'),
          unitId: row.readIntOrNull('unit_id') ?? 0,
          unitName: row.readStringOrNull('unit_name'),
          kind: row.readStringOrDefault('kind', 'card'),
          serial: row.readStringOrNull('serial'),
          status: row.readStringOrNull('status'),
          blockReason: row.readStringOrNull('block_reason'),
          blockedAt: row.readLocalDateTimeOrNull('blocked_at'),
          issuedAt: row.readLocalDateTimeOrNull('issued_at'),
          lastUsedAt: row.readLocalDateTimeOrNull('last_used_at'),
          pickupAtDesk: row.readBoolOrDefault('pickup_at_desk'),
          version: row.readIntOrNull('version') ?? 0,
        ),
    ];
  }

  @override
  Future<void> blockCredential({
    required String credentialId,
    required String reason,
    required bool replacement,
  }) =>
      _rpc.callRpcFunction('block_credential', {
        'p_credential_id': credentialId,
        'p_reason': reason,
        'p_replacement': replacement,
      });

  @override
  Future<void> issueCredential({
    required String membershipId,
    required String kind,
    String? serial,
  }) =>
      _rpc.callRpcFunction('issue_credential', {
        'p_membership_id': membershipId,
        'p_kind': kind,
        'p_serial': (serial?.trim().isEmpty ?? true) ? null : serial!.trim(),
      });

  @override
  Future<void> restrictServices({
    required int unitId,
    required String reason,
    required List<String> services,
    String? note,
  }) =>
      _rpc.callRpcFunction('restrict_services', {
        'p_unit_id': unitId,
        'p_reason': reason,
        'p_services': services,
        'p_note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      });

  @override
  Future<void> liftRestriction(String restrictionId) =>
      _rpc.callRpcFunction('lift_restriction', {
        'p_restriction_id': restrictionId,
      });

  @override
  Future<void> suspendUnit({
    required int unitId,
    required String kind,
    required String startsOn,
    String? endsOn,
  }) =>
      _rpc.callRpcFunction('suspend_unit', {
        'p_unit_id': unitId,
        'p_kind': kind,
        'p_starts_on': startsOn,
        'p_ends_on': (endsOn?.trim().isEmpty ?? true) ? null : endsOn!.trim(),
      });

  @override
  Future<void> liftUnitSuspension(String suspensionId) =>
      _rpc.callRpcFunction('lift_unit_suspension', {'p_id': suspensionId});

  @override
  Future<VisitorRulesImpactEntity> previewVisitorRulesImpact({
    required int compoundId,
    required Map<String, dynamic> change,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'visitor_rules_impact',
          {'p_compound_id': compoundId, 'p_change': change},
        ) ??
        const <String, dynamic>{};
    return VisitorRulesImpactEntity(
      affectedPasses: json.readIntOrNull('affected_passes') ?? 0,
      ownersToNotify: json.readIntOrNull('owners_to_notify') ?? 0,
      examples: json.readListOfStrings('examples'),
    );
  }

  @override
  Future<void> saveVisitorRules({
    required int compoundId,
    required Map<String, dynamic> change,
    required int expectedImpact,
  }) =>
      _rpc.callRpcFunction('save_visitor_rules', {
        'p_compound_id': compoundId,
        'p_change': change,
        'p_expected_impact': expectedImpact,
      });

  @override
  Future<void> endLease({
    required String membershipId,
    required String endsOn,
    required bool ownerMovesIn,
  }) =>
      _rpc.callRpcFunction('end_lease', {
        'p_membership_id': membershipId,
        'p_ends_on': endsOn,
        'p_owner_moves_in': ownerMovesIn,
      });

  @override
  Future<void> decideHouseholdMember({
    required String invitationId,
    required bool approve,
    String? reason,
  }) =>
      _rpc.callRpcFunction('decide_household_member', {
        'p_invitation_id': invitationId,
        'p_approve': approve,
        'p_reason': (reason?.trim().isEmpty ?? true) ? null : reason!.trim(),
      });

  @override
  Future<List<ResidentDocumentEntity>> getResidentDocuments(
      int profileId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'resident_documents',
      {'p_profile_id': profileId},
    );
    return [
      for (final row in rows)
        ResidentDocumentEntity(
          id: row.readIntOrNull('document_id') ?? 0,
          kind: row.readStringOrDefault('kind', 'other'),
          hasFile: row.readBoolOrDefault('has_file'),
          titleArabic: row.readStringOrNull('title_a'),
          titleEnglish: row.readStringOrNull('title_e'),
          unitName: row.readStringOrNull('unit_name'),
          docDate: row.readLocalDateTimeOrNull('doc_date'),
          expiryDate: row.readLocalDateTimeOrNull('expiry_date'),
          reviewStatus: row.readStringOrNull('review_status'),
          storagePath: row.readStringOrNull('storage_path'),
        ),
    ];
  }

  @override
  Future<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'unit_active_suspension',
      {'p_unit_id': unitId},
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return UnitSuspensionEntity(
      id: row.readStringOrDefault('suspension_id'),
      kind: row.readStringOrDefault('kind'),
      startsOn: row.readLocalDateTimeOrNull('starts_on'),
      endsOn: row.readLocalDateTimeOrNull('ends_on'),
    );
  }
}

class ResidentsRepositoryImpl implements ResidentsRepository {
  ResidentsRepositoryImpl(this._remote);

  final ResidentsRemoteDataSource _remote;

  @override
  ResultFuture<List<ResidentsInboxRowEntity>> getInbox(int compoundId) =>
      runAndCatchFailure(() => _remote.getInbox(compoundId));

  @override
  ResultFuture<RegistrationReviewEntity> getRegistrationReview(
          String registrationId) =>
      runAndCatchFailure(() => _remote.getRegistrationReview(registrationId));

  @override
  ResultVoid approveRegistration(
          {required String registrationId, required int version}) =>
      runAndCatchFailure(() => _remote.approveRegistration(
          registrationId: registrationId, version: version));

  @override
  ResultVoid rejectRegistration(
          {required String registrationId,
          required String reasonCode,
          required String message,
          required int version}) =>
      runAndCatchFailure(() => _remote.rejectRegistration(
          registrationId: registrationId,
          reasonCode: reasonCode,
          message: message,
          version: version));

  @override
  ResultVoid requestRegistrationInfo(
          {required String registrationId,
          required String message,
          required int version}) =>
      runAndCatchFailure(() => _remote.requestRegistrationInfo(
          registrationId: registrationId, message: message, version: version));

  @override
  ResultVoid approveTenantRequest(
          {required String requestId, required int version}) =>
      runAndCatchFailure(() =>
          _remote.approveTenantRequest(requestId: requestId, version: version));

  @override
  ResultVoid askOwnerForLease(
          {required String requestId, required int version}) =>
      runAndCatchFailure(() =>
          _remote.askOwnerForLease(requestId: requestId, version: version));

  @override
  ResultVoid decideListing(
          {required String listingId, required bool publish, String? reason}) =>
      runAndCatchFailure(() => _remote.decideListing(
          listingId: listingId, publish: publish, reason: reason));

  @override
  ResultFuture<List<ComplaintRowEntity>> getComplaints(
          {required int compoundId, required String status}) =>
      runAndCatchFailure(
          () => _remote.getComplaints(compoundId: compoundId, status: status));

  @override
  ResultFuture<List<ComplaintMessageEntity>> getComplaintMessages(
          String complaintId) =>
      runAndCatchFailure(() => _remote.getComplaintMessages(complaintId));

  @override
  ResultVoid postComplaintMessage(
          {required String complaintId, required String body}) =>
      runAndCatchFailure(() =>
          _remote.postComplaintMessage(complaintId: complaintId, body: body));

  @override
  ResultVoid closeComplaint(
          {required String complaintId, required String closingMessage}) =>
      runAndCatchFailure(() => _remote.closeComplaint(
          complaintId: complaintId, closingMessage: closingMessage));

  @override
  ResultFuture<List<UnitRowEntity>> getUnits(
          {required int compoundId, String? filter}) =>
      runAndCatchFailure(
          () => _remote.getUnits(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<List<VisitorRuleEntity>> getVisitorRules(int compoundId) =>
      runAndCatchFailure(() => _remote.getVisitorRules(compoundId));

  @override
  ResultFuture<ResidentProfileEntity> getResidentProfile(int profileId) =>
      runAndCatchFailure(() => _remote.getResidentProfile(profileId));

  @override
  ResultFuture<List<ResidentSearchRowEntity>> searchResidents(
          {required int compoundId, required String query}) =>
      runAndCatchFailure(
          () => _remote.searchResidents(compoundId: compoundId, query: query));

  @override
  ResultFuture<List<UnitHouseholdRowEntity>> getUnitHousehold(int unitId) =>
      runAndCatchFailure(() => _remote.getUnitHousehold(unitId));

  @override
  ResultVoid setMemberPermissions(
          {required String membershipId,
          required bool visitorPasses,
          required bool familyMembers,
          required bool facilityBooking,
          required bool registerCars}) =>
      runAndCatchFailure(() => _remote.setMemberPermissions(
          membershipId: membershipId,
          visitorPasses: visitorPasses,
          familyMembers: familyMembers,
          facilityBooking: facilityBooking,
          registerCars: registerCars));

  @override
  ResultFuture<List<ResidentCardRowEntity>> getCards(
          {required int compoundId, required String filter}) =>
      runAndCatchFailure(
          () => _remote.getCards(compoundId: compoundId, filter: filter));

  @override
  ResultVoid blockCredential(
          {required String credentialId,
          required String reason,
          required bool replacement}) =>
      runAndCatchFailure(() => _remote.blockCredential(
          credentialId: credentialId,
          reason: reason,
          replacement: replacement));

  @override
  ResultVoid issueCredential(
          {required String membershipId,
          required String kind,
          String? serial}) =>
      runAndCatchFailure(() => _remote.issueCredential(
          membershipId: membershipId, kind: kind, serial: serial));

  @override
  ResultVoid restrictServices(
          {required int unitId,
          required String reason,
          required List<String> services,
          String? note}) =>
      runAndCatchFailure(() => _remote.restrictServices(
          unitId: unitId, reason: reason, services: services, note: note));

  @override
  ResultVoid liftRestriction(String restrictionId) =>
      runAndCatchFailure(() => _remote.liftRestriction(restrictionId));

  @override
  ResultVoid suspendUnit(
          {required int unitId,
          required String kind,
          required String startsOn,
          String? endsOn}) =>
      runAndCatchFailure(() => _remote.suspendUnit(
          unitId: unitId, kind: kind, startsOn: startsOn, endsOn: endsOn));

  @override
  ResultVoid liftUnitSuspension(String suspensionId) =>
      runAndCatchFailure(() => _remote.liftUnitSuspension(suspensionId));

  @override
  ResultFuture<VisitorRulesImpactEntity> previewVisitorRulesImpact(
          {required int compoundId, required Map<String, dynamic> change}) =>
      runAndCatchFailure(() => _remote.previewVisitorRulesImpact(
          compoundId: compoundId, change: change));

  @override
  ResultVoid saveVisitorRules(
          {required int compoundId,
          required Map<String, dynamic> change,
          required int expectedImpact}) =>
      runAndCatchFailure(() => _remote.saveVisitorRules(
          compoundId: compoundId,
          change: change,
          expectedImpact: expectedImpact));

  @override
  ResultVoid endLease(
          {required String membershipId,
          required String endsOn,
          required bool ownerMovesIn}) =>
      runAndCatchFailure(() => _remote.endLease(
          membershipId: membershipId,
          endsOn: endsOn,
          ownerMovesIn: ownerMovesIn));

  @override
  ResultVoid decideHouseholdMember(
          {required String invitationId,
          required bool approve,
          String? reason}) =>
      runAndCatchFailure(() => _remote.decideHouseholdMember(
          invitationId: invitationId, approve: approve, reason: reason));

  @override
  ResultFuture<List<ResidentDocumentEntity>> getResidentDocuments(
          int profileId) =>
      runAndCatchFailure(() => _remote.getResidentDocuments(profileId));

  @override
  ResultFuture<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId) =>
      runAndCatchFailure(() => _remote.getUnitActiveSuspension(unitId));
}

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

class ResidentsInboxCategoryCubit extends Cubit<ResidentsInboxCategoryState> {
  ResidentsInboxCategoryCubit(
    this.getResidentsInboxUseCase,
    this.putHouseholdMemberDecisionUseCase, {
    required this.compoundId,
    required this.kind,
  }) : super(const ResidentsInboxCategoryInitialState());

  final GetResidentsInbox getResidentsInboxUseCase;
  final DecideHouseholdMember putHouseholdMemberDecisionUseCase;
  final int compoundId;
  final String kind;

  Future<void> getRows() async {
    emit(const ResidentsInboxCategoryLoadingState());
    final result = await getResidentsInboxUseCase(compoundId);
    result.fold(
      (failure) => emit(ResidentsInboxCategoryFailureState(
          message: failure.toLocalizedMessage())),
      (rows) {
        final kindRows = getInboxRowsOfKind(rows, kind);
        emit(kindRows.isEmpty
            ? const ResidentsInboxCategoryEmptyState()
            : ResidentsInboxCategorySuccessState(rows: kindRows));
      },
    );
  }

  Future<void> putHouseholdMemberDecision(
      {required String invitationId, required bool isApproved}) async {
    final rows = state.rows;
    final result = await putHouseholdMemberDecisionUseCase(
      DecideHouseholdMemberParams(
          invitationId: invitationId, approve: isApproved, reason: null),
    );
    result.fold(
      (failure) => emit(ResidentsInboxCategoryDecisionFailureState(
          message: failure.toLocalizedMessage(), rows: rows)),
      (_) => emit(ResidentsInboxCategoryDecisionSuccessState(
          isApproved: isApproved, rows: rows)),
    );
  }
}

sealed class ResidentsInboxCategoryState {
  const ResidentsInboxCategoryState({this.rows = const []});

  final List<ResidentsInboxRowEntity> rows;
}

final class ResidentsInboxCategoryInitialState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryInitialState();
}

final class ResidentsInboxCategoryLoadingState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryLoadingState();
}

final class ResidentsInboxCategorySuccessState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategorySuccessState({required super.rows});
}

final class ResidentsInboxCategoryEmptyState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryEmptyState();
}

final class ResidentsInboxCategoryFailureState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryFailureState({required this.message});

  final String message;
}

final class ResidentsInboxCategoryDecisionSuccessState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryDecisionSuccessState(
      {required this.isApproved, required super.rows});

  final bool isApproved;
}

final class ResidentsInboxCategoryDecisionFailureState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryDecisionFailureState(
      {required this.message, required super.rows});

  final String message;
}

class ResidentsSearchCubit extends Cubit<ResidentsSearchState> {
  ResidentsSearchCubit(this.searchCompoundResidentsUseCase,
      {required this.compoundId})
      : super(const ResidentsSearchInitialState());

  final SearchCompoundResidents searchCompoundResidentsUseCase;
  final int compoundId;

  final TextEditingController searchController = TextEditingController();

  Future<void> getResidents() async {
    final filterIndex = state.filterIndex;
    if (!getIsSearchQueryReady(searchController.text)) {
      emit(ResidentsSearchNeedsMoreLettersState(filterIndex: filterIndex));
      return;
    }
    emit(ResidentsSearchLoadingState(filterIndex: filterIndex));
    final result = await searchCompoundResidentsUseCase(
      SearchCompoundResidentsParams(
          compoundId: compoundId, query: searchController.text.trim()),
    );
    result.fold(
      (failure) => emit(ResidentsSearchFailureState(
          message: failure.toLocalizedMessage(), filterIndex: filterIndex)),
      (rows) => emit(rows.isEmpty
          ? ResidentsSearchEmptyState(filterIndex: filterIndex)
          : ResidentsSearchSuccessState(rows: rows, filterIndex: filterIndex)),
    );
  }

  void selectFilter(int filterIndex) => emit(ResidentsSearchSuccessState(
      rows: state.rows, filterIndex: filterIndex));

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }
}

sealed class ResidentsSearchState {
  const ResidentsSearchState({this.rows = const [], this.filterIndex = 0});

  final List<ResidentSearchRowEntity> rows;
  final int filterIndex;
}

final class ResidentsSearchInitialState extends ResidentsSearchState {
  const ResidentsSearchInitialState();
}

final class ResidentsSearchLoadingState extends ResidentsSearchState {
  const ResidentsSearchLoadingState({super.filterIndex});
}

final class ResidentsSearchSuccessState extends ResidentsSearchState {
  const ResidentsSearchSuccessState({
    required super.rows,
    required super.filterIndex,
  });
}

final class ResidentsSearchEmptyState extends ResidentsSearchState {
  const ResidentsSearchEmptyState({super.filterIndex});
}

final class ResidentsSearchNeedsMoreLettersState extends ResidentsSearchState {
  const ResidentsSearchNeedsMoreLettersState({super.filterIndex});
}

final class ResidentsSearchFailureState extends ResidentsSearchState {
  const ResidentsSearchFailureState({required this.message, super.filterIndex});

  final String message;
}

class ResidentsUnitSuspensionCubit extends Cubit<ResidentsUnitSuspensionState> {
  ResidentsUnitSuspensionCubit(
    this.getUnitActiveSuspensionUseCase,
    this.postUnitSuspensionUseCase,
    this.deleteUnitSuspensionUseCase, {
    required this.unitId,
    required DateTime today,
  }) : super(ResidentsUnitSuspensionInitialState(startsOn: today)) {
    fromController.text = getDateText(today);
  }

  final GetUnitActiveSuspensionUseCase getUnitActiveSuspensionUseCase;
  final SuspendUnit postUnitSuspensionUseCase;
  final LiftUnitSuspension deleteUnitSuspensionUseCase;
  final int unitId;

  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();

  Future<void> getActiveSuspension() async {
    final startsOn = state.startsOn;
    emit(ResidentsUnitSuspensionLoadingState(startsOn: startsOn));
    final result = await getUnitActiveSuspensionUseCase(unitId);
    result.fold(
      (failure) => emit(ResidentsUnitSuspensionFailureState(
          message: failure.toLocalizedMessage(), startsOn: startsOn)),
      (suspension) => emit(ResidentsUnitSuspensionSuccessState(
        startsOn: startsOn,
        kindIndex: getUnitSuspensionKindIndex(suspension?.kind),
        activeSuspension: suspension,
      )),
    );
  }

  void selectKind(int kindIndex) => emit(ResidentsUnitSuspensionSuccessState(
        startsOn: state.startsOn,
        kindIndex: kindIndex,
        endsOn: state.endsOn,
        activeSuspension: state.activeSuspension,
      ));

  void putStartsOn(DateTime startsOn) {
    fromController.text = getDateText(startsOn);
    toController.clear();
    emit(ResidentsUnitSuspensionSuccessState(
      startsOn: startsOn,
      kindIndex: state.kindIndex,
      activeSuspension: state.activeSuspension,
    ));
  }

  void putEndsOn(DateTime? endsOn) {
    toController.text = getDateText(endsOn);
    emit(ResidentsUnitSuspensionSuccessState(
      startsOn: state.startsOn,
      kindIndex: state.kindIndex,
      endsOn: endsOn,
      activeSuspension: state.activeSuspension,
    ));
  }

  Future<void> postUnitSuspension() async {
    final current = state;
    emit(ResidentsUnitSuspensionSaveLoadingState(
      startsOn: current.startsOn,
      kindIndex: current.kindIndex,
      endsOn: current.endsOn,
      activeSuspension: current.activeSuspension,
    ));
    final endsOn = current.endsOn;
    final result = await postUnitSuspensionUseCase(SuspendUnitParams(
      unitId: unitId,
      kind: unitSuspensionKinds[current.kindIndex],
      startsOn: getDateValue(current.startsOn),
      endsOn: endsOn == null ? null : getDateValue(endsOn),
    ));
    result.fold(
      (failure) => emit(ResidentsUnitSuspensionSaveFailureState(
        message: failure.toLocalizedMessage(),
        startsOn: current.startsOn,
        kindIndex: current.kindIndex,
        endsOn: current.endsOn,
        activeSuspension: current.activeSuspension,
      )),
      (_) => emit(ResidentsUnitSuspensionSaveSuccessState(
          isLifted: false, startsOn: current.startsOn)),
    );
  }

  Future<void> deleteUnitSuspension(String suspensionId) async {
    final current = state;
    emit(ResidentsUnitSuspensionSaveLoadingState(
      startsOn: current.startsOn,
      kindIndex: current.kindIndex,
      endsOn: current.endsOn,
      activeSuspension: current.activeSuspension,
    ));
    final result = await deleteUnitSuspensionUseCase(suspensionId);
    result.fold(
      (failure) => emit(ResidentsUnitSuspensionSaveFailureState(
        message: failure.toLocalizedMessage(),
        startsOn: current.startsOn,
        kindIndex: current.kindIndex,
        endsOn: current.endsOn,
        activeSuspension: current.activeSuspension,
      )),
      (_) => emit(ResidentsUnitSuspensionSaveSuccessState(
          isLifted: true, startsOn: current.startsOn)),
    );
  }

  @override
  Future<void> close() {
    fromController.dispose();
    toController.dispose();
    return super.close();
  }
}

sealed class ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionState({
    required this.startsOn,
    this.kindIndex = 0,
    this.endsOn,
    this.activeSuspension,
  });

  final int kindIndex;
  final DateTime startsOn;
  final DateTime? endsOn;
  final UnitSuspensionEntity? activeSuspension;
}

final class ResidentsUnitSuspensionInitialState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionInitialState({required super.startsOn});
}

final class ResidentsUnitSuspensionLoadingState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionLoadingState({required super.startsOn});
}

final class ResidentsUnitSuspensionSuccessState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSuccessState({
    required super.startsOn,
    super.kindIndex,
    super.endsOn,
    super.activeSuspension,
  });
}

final class ResidentsUnitSuspensionFailureState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionFailureState(
      {required this.message, required super.startsOn});

  final String message;
}

final class ResidentsUnitSuspensionSaveLoadingState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSaveLoadingState({
    required super.startsOn,
    super.kindIndex,
    super.endsOn,
    super.activeSuspension,
  });
}

final class ResidentsUnitSuspensionSaveSuccessState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSaveSuccessState(
      {required this.isLifted, required super.startsOn});

  final bool isLifted;
}

final class ResidentsUnitSuspensionSaveFailureState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSaveFailureState({
    required this.message,
    required super.startsOn,
    super.kindIndex,
    super.endsOn,
    super.activeSuspension,
  });

  final String message;
}

/// Shared reads and texts of the resident-services screens.
abstract final class ResidentsBackend {
  static ResultFuture<List<ResidentsInboxRowEntity>> loadInbox() =>
      StaffCompound.run(
          (compoundId) => serviceLocator<GetResidentsInbox>()(compoundId));

  /// One inbox row (for its summary and version).
  static ResultFuture<ResidentsInboxRowEntity> loadInboxRow(String id) async {
    final result = await loadInbox();
    return result.flatMap((rows) {
      for (final row in rows) {
        if (row.id == id) return Right(row);
      }
      return Left(const NotFoundFailure());
    });
  }

  static const Set<String> shownInboxKinds = {
    'registration',
    'tenant_request',
    'household_member',
    'listing',
  };

  static String? occupancyLabel(String? code) => switch (code) {
        'occupied' => LocaleKeys.residentsUnitsOccupied.tr(),
        'rented' => LocaleKeys.residentsUnitsRented.tr(),
        'vacant' => LocaleKeys.residentsUnitsVacant.tr(),
        _ => null,
      };

  static String roleLabel(String? code) => switch (code) {
        'owner_occupier' => LocaleKeys.residentsBackendRoleOwnerOccupier.tr(),
        'owner_landlord' => LocaleKeys.residentsBackendRoleOwnerLandlord.tr(),
        'tenant' => LocaleKeys.residentsBackendRoleTenant.tr(),
        'household_adult' => LocaleKeys.residentsBackendRoleHouseholdAdult.tr(),
        'household_junior' =>
          LocaleKeys.residentsBackendRoleHouseholdJunior.tr(),
        _ => '',
      };

  static ResidentsInboxKind kindOf(String code) => switch (code) {
        'tenant_request' || 'tenant' => ResidentsInboxKind.tenantRequest,
        'listing' || 'ad' || 'classified' => ResidentsInboxKind.classifiedAd,
        'lost_card' || 'card' || 'credential' => ResidentsInboxKind.lostCard,
        _ => ResidentsInboxKind.registration,
      };

  static ResidentsInboxItemEntity itemOf(ResidentsInboxRowEntity row) {
    final kind = kindOf(row.kind);
    final createdAt = row.createdAt;
    final kindLabel = row.kind == 'household_member'
        ? LocaleKeys.residentsBackendKindHousehold.tr()
        : switch (kind) {
            ResidentsInboxKind.registration =>
              LocaleKeys.residentsBackendKindRegistration.tr(),
            ResidentsInboxKind.classifiedAd =>
              LocaleKeys.residentsBackendKindListing.tr(),
            ResidentsInboxKind.lostCard =>
              LocaleKeys.residentsBackendKindCard.tr(),
            ResidentsInboxKind.tenantRequest =>
              LocaleKeys.residentsBackendKindTenant.tr(),
          };
    return ResidentsInboxItemEntity(
      id: row.id,
      kind: kind,
      icon: switch (kind) {
        ResidentsInboxKind.registration => AppIcons.userPlus,
        ResidentsInboxKind.classifiedAd => AppIcons.tag,
        ResidentsInboxKind.lostCard => AppIcons.creditCard,
        ResidentsInboxKind.tenantRequest => AppIcons.keyRound,
      },
      title: row.title ??
          row.summary.readStringOrNull('name') ??
          row.summary.readStringOrNull('tenant_name') ??
          row.summary.readStringOrNull('accepted_by_name') ??
          kindLabel,
      line: [kindLabel, row.summary.readStringOrNull('unit_name')]
          .whereType<String>()
          .join(' · '),
      time: createdAt == null ? '' : clockOf(createdAt),
    );
  }
}

abstract final class ResidentsRoutes {
  static const String inbox = '/residents/inbox';
  static const String residents = '/residents/residents';
  static const String units = '/residents/units';
  static const String complaints = '/residents/complaints';
  static const String more = '/residents/more';
  static const String cardsSegment = 'cards';
  static const String cards = '$more/$cardsSegment';
  static const String issueCardSegment = 'issue';
  static const String issueCard = '$cards/$issueCardSegment';
  static const String blockCardSegment = 'block/:$idParam';
  static const String cardDetailSegment = 'card/:$idParam';
  static const String complaintSegment = 'complaint/:$idParam';
  static const String rulesSegment = 'visitor-rules';
  static const String rules = '$more/$rulesSegment';
  static const String ruleSegment = 'rule/:$idParam';
  static const String residentSegment = 'resident/:$idParam';
  static const String restrictSegment = 'restrict';
  static const String permissionsSegment = 'permissions';
  static const String unitSegment = 'unit/:$idParam';
  static const String ownerSegment = 'owner';
  static const String tenantSegment = 'tenant';
  static const String suspendSegment = 'suspend';
  static const String tenantRequestSegment = 'tenant-request/:$idParam';
  static const String adSegment = 'ad/:$idParam';
  static const String transferSegment = 'transfer';
  static const String buyerSegment = 'buyer';
  static const String contractSegment = 'contract';
  static const String idParam = 'id';
  static const String notificationsSegment = 'notifications';
  static const String inboxCategorySegment = 'category/:$idParam';
  static const String notifications = '$inbox/$notificationsSegment';
  static const String registrationSegment = 'registration/:$idParam';
  static const String idReviewSegment = 'id-review';
  static const String rejectSegment = 'reject';

  static String registration(String id) => '$inbox/registration/$id';

  static String idReview(String id) => '${registration(id)}/$idReviewSegment';

  static String reject(String id) => '${idReview(id)}/$rejectSegment';

  static String resident(String id) => '$residents/resident/$id';

  static String restrict(String id) => '${resident(id)}/$restrictSegment';

  static String permissions(String id) => '${resident(id)}/$permissionsSegment';

  static String unit(String id) => '$units/unit/$id';

  static String owner(String unitId) => '${unit(unitId)}/$ownerSegment';

  static String tenant(String unitId) => '${unit(unitId)}/$tenantSegment';

  static String suspend(String unitId) => '${unit(unitId)}/$suspendSegment';

  static String tenantRequest(String id) => '$inbox/tenant-request/$id';

  static String ad(String id) => '$inbox/ad/$id';

  static String inboxCategory(String kind) => '$inbox/category/$kind';

  static String complaint(String id) => '$complaints/complaint/$id';

  static String blockCard(String id) => '$cards/block/$id';

  static String cardDetail(String id) => '$cards/card/$id';

  static String inboxBlockCard(String id) => '$inbox/block/$id';

  static String editRule(String id) => '$rules/rule/$id';

  static String transfer(String unitId) => '${unit(unitId)}/$transferSegment';

  static String transferBuyer(String unitId) =>
      '${transfer(unitId)}/$buyerSegment';

  static String transferContract(String unitId) =>
      '${transferBuyer(unitId)}/$contractSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'inbox':
        return AppEnv.hasBackend
            ? const StaffResidentsInboxScreen()
            : const ResidentsInboxScreen();
      case 'residents':
        return AppEnv.hasBackend
            ? const ResidentsSearchPage()
            : const ResidentsListScreen();
      case 'units':
        return AppEnv.hasBackend
            ? const StaffResidentsUnitsScreen()
            : const ResidentsUnitsScreen();
      case 'complaints':
        return AppEnv.hasBackend
            ? const StaffResidentsComplaintsScreen()
            : const ResidentsComplaintsScreen();
      case 'more':
        return const ResidentsMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'inbox' => [
          _blockCardRoute(rootNavigatorKey),
          GoRoute(
            path: inboxCategorySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) =>
                ResidentsInboxCategoryPage(kind: _id(state)),
          ),
          GoRoute(
            path: notificationsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const StaffGateNotificationsScreen(),
          ),
          GoRoute(
            path: adSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffResidentsAdScreen(adId: _id(state))
                : ResidentsAdScreen(adId: _id(state)),
          ),
          GoRoute(
            path: tenantRequestSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffResidentsTenantRequestScreen(requestId: _id(state))
                : ResidentsTenantRequestScreen(requestId: _id(state)),
          ),
          GoRoute(
            path: registrationSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffResidentsIdReviewScreen(registrationId: _id(state))
                : ResidentsRegistrationScreen(registrationId: _id(state)),
            routes: [
              GoRoute(
                path: idReviewSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) =>
                    ResidentsIdReviewScreen(registrationId: _id(state)),
                routes: [
                  GoRoute(
                    path: rejectSegment,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final review = state.extra;
                      return review is RegistrationReviewEntity
                          ? StaffResidentsRejectScreen(review: review)
                          : ResidentsRejectScreen(registrationId: _id(state));
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      'residents' => [
          GoRoute(
            path: residentSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final rawId = _id(state);
              final profileId = int.tryParse(rawId);
              if (AppEnv.hasBackend && profileId != null) {
                return StaffResidentsResidentScreen(profileId: profileId);
              }
              return ResidentsResidentScreen(residentId: rawId);
            },
            routes: [
              GoRoute(
                path: restrictSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final rawId = _id(state);
                  final profileId = int.tryParse(rawId);
                  if (AppEnv.hasBackend && profileId != null) {
                    return StaffResidentsRestrictScreen(profileId: profileId);
                  }
                  return ResidentsRestrictScreen(residentId: rawId);
                },
              ),
              GoRoute(
                path: permissionsSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final rawId = _id(state);
                  final profileId = int.tryParse(rawId);
                  if (AppEnv.hasBackend && profileId != null) {
                    return StaffResidentsPermissionsScreen(
                        profileId: profileId);
                  }
                  return ResidentsPermissionsScreen(residentId: rawId);
                },
              ),
            ],
          ),
        ],
      'units' => [
          GoRoute(
            path: unitSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final rawId = _id(state);
              final unitId = int.tryParse(rawId);
              final extra = state.extra;
              if (AppEnv.hasBackend && unitId != null) {
                return StaffResidentsUnitScreen(
                  unitId: unitId,
                  unitRow: extra is UnitRowEntity ? extra : null,
                );
              }
              return ResidentsUnitScreen(unitId: rawId);
            },
            routes: [
              GoRoute(
                path: ownerSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final profileId = state.extra;
                  if (AppEnv.hasBackend && profileId is int) {
                    return StaffResidentsOwnerRecordScreen(
                        profileId: profileId);
                  }
                  return ResidentsOwnerRecordScreen(unitId: _id(state));
                },
              ),
              GoRoute(
                path: tenantSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final profileId = state.extra;
                  if (AppEnv.hasBackend && profileId is int) {
                    return StaffResidentsTenantRecordScreen(
                        profileId: profileId);
                  }
                  return ResidentsTenantRecordScreen(unitId: _id(state));
                },
              ),
              GoRoute(
                path: suspendSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final rawId = _id(state);
                  final unitId = int.tryParse(rawId);
                  final extra = state.extra;
                  if (AppEnv.hasBackend && unitId != null) {
                    return ResidentsUnitSuspensionPage(
                      unitId: unitId,
                      unitRow: extra is UnitRowEntity ? extra : null,
                    );
                  }
                  return ResidentsSuspendScreen(unitId: rawId);
                },
              ),
              GoRoute(
                path: transferSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) =>
                    ResidentsTransferSellerScreen(unitId: _id(state)),
                routes: [
                  GoRoute(
                    path: buyerSegment,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        ResidentsTransferBuyerScreen(unitId: _id(state)),
                    routes: [
                      GoRoute(
                        path: contractSegment,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) =>
                            ResidentsTransferContractScreen(unitId: _id(state)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      'complaints' => [
          GoRoute(
            path: complaintSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final complaint = state.extra;
              return complaint is ComplaintRowEntity
                  ? StaffResidentsComplaintScreen(complaint: complaint)
                  : ResidentsComplaintScreen(complaintId: _id(state));
            },
          ),
        ],
      'more' => [
          GoRoute(
            path: cardsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffResidentsCardsScreen()
                : const ResidentsCardsScreen(),
            routes: [
              GoRoute(
                path: issueCardSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? const StaffResidentsIssueCardScreen()
                    : const ResidentsIssueCardScreen(),
              ),
              _blockCardRoute(rootNavigatorKey),
              GoRoute(
                path: cardDetailSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => ResidentsCardDetailPage(
                    card: state.extra! as ResidentCardRowEntity),
              ),
            ],
          ),
          GoRoute(
            path: rulesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffResidentsRulesScreen()
                : const ResidentsRulesScreen(),
            routes: [
              GoRoute(
                path: ruleSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final extra = state.extra;
                  if (AppEnv.hasBackend) {
                    return StaffResidentsEditRuleScreen(
                      ruleKind: _id(state),
                      initialRule: extra is VisitorRuleEntity ? extra : null,
                    );
                  }
                  return ResidentsEditRuleScreen(ruleId: _id(state));
                },
              ),
            ],
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _blockCardRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: blockCardSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          if (AppEnv.hasBackend) {
            return StaffResidentsBlockCardScreen(
              credentialId: _id(state),
              card: extra is ResidentCardRowEntity ? extra : null,
            );
          }
          return ResidentsBlockCardScreen(cardId: _id(state));
        },
      );
}

class ResidentsAdScreen extends StatelessWidget {
  const ResidentsAdScreen({super.key, required this.adId});

  final String adId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsAdTitle.tr()),
      body: ResidentsAdBody(
        title: LocaleKeys.residentsSampleBikeTitle.tr(),
        description: LocaleKeys.residentsSampleBikeDescription.tr(),
        facts: [
          AppInfoLineData(
              icon: AppIcons.banknote,
              label: LocaleKeys.residentsAdPrice.tr(),
              value: formatMoney(1500)),
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.residentsAdAdvertiser.tr(),
            value: LocaleKeys.residentsSampleLostCardLine.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsAdHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsAdRejectWithReason.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsAdPublish.tr(),
          icon: AppIcons.check,
          onPressed: () => context.go(ResidentsRoutes.inbox),
        ),
      ),
    );
  }
}

class ResidentsBlockCardScreen extends StatelessWidget {
  const ResidentsBlockCardScreen({super.key, required this.cardId});

  final String cardId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.searchX,
          title: LocaleKeys.residentsBlockCardLost.tr(),
          line: LocaleKeys.residentsBlockCardLostLine
              .tr(namedArgs: {'name': LocaleKeys.residentsSampleMonaName.tr()}),
        ),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.residentsBlockCardStolen.tr(),
          line: LocaleKeys.residentsBlockCardStolenLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleHelp,
          title: LocaleKeys.residentsBlockCardOther.tr(),
          line: LocaleKeys.residentsBlockCardOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsBlockCardTitle.tr()),
      body: ResidentsBlockCardBody(
        cardTitle: LocaleKeys.residentsBlockCardCardOf
            .tr(namedArgs: {'name': LocaleKeys.residentsSampleMonaName.tr()}),
        cardLine: LocaleKeys.residentsBlockCardAccessCardEnding
            .tr(namedArgs: {'digits': ltrIsolate('7731')}),
        reasons: _reasons,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsBlockCardHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsBlockCardBlock.tr(),
          icon: AppIcons.ban,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsCardDetailPage extends StatelessWidget {
  const ResidentsCardDetailPage({super.key, required this.card});

  final ResidentCardRowEntity card;

  @override
  Widget build(BuildContext context) => ResidentsCardDetailScreen(card: card);
}

class ResidentsCardDetailScreen extends StatelessWidget {
  const ResidentsCardDetailScreen({super.key, required this.card});

  final ResidentCardRowEntity card;

  Future<void> _openBlock(BuildContext context) async {
    final isBlocked = await context.push<bool>(
      ResidentsRoutes.blockCard(card.credentialId),
      extra: card,
    );
    if (isBlocked == true && context.mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow:
          AppBackRow(title: LocaleKeys.residentsBackendCardDetailTitle.tr()),
      body: ResidentsCardDetailViewBody(card: card),
      pinned: card.status == null || card.status == 'active'
          ? AppPinnedActions(
              explanation: LocaleKeys.residentsBlockCardHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsBlockCardBlock.tr(),
                icon: AppIcons.ban,
                onPressed: () => _openBlock(context),
              ),
            )
          : null,
    );
  }
}

class ResidentsCardDetailViewBody extends StatelessWidget {
  const ResidentsCardDetailViewBody({super.key, required this.card});

  final ResidentCardRowEntity card;

  @override
  Widget build(BuildContext context) {
    final lines = [
      AppInfoLineData(
        icon: getCardIcon(card.kind),
        label: LocaleKeys.residentsBackendCardKind.tr(),
        value: getCardKindText(card.kind),
      ),
      if (card.serial case final serial? when serial.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.hash,
          label: LocaleKeys.residentsBackendCardSerial.tr(),
          value: serial,
        ),
      AppInfoLineData(
        icon: AppIcons.user,
        label: LocaleKeys.residentsBackendCardHolder.tr(),
        value: card.holderName,
      ),
      if (card.unitName case final unitName? when unitName.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.building,
          label: LocaleKeys.residentsBackendCardUnit.tr(),
          value: unitName,
        ),
      if (card.issuedAt case final issuedAt?)
        AppInfoLineData(
          icon: AppIcons.calendar,
          label: LocaleKeys.residentsBackendCardIssuedAt.tr(),
          value: getDateText(issuedAt),
        ),
      if (card.lastUsedAt case final lastUsedAt?)
        AppInfoLineData(
          icon: AppIcons.clock,
          label: LocaleKeys.residentsBackendCardLastUsed.tr(),
          value: getDateText(lastUsedAt),
        ),
      if (card.blockReason case final reason? when reason.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.ban,
          label: LocaleKeys.residentsBackendCardBlockReason.tr(),
          value: reason,
        ),
    ];
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(
              icon: getCardIcon(card.kind),
              label: getCardStatusText(card.status),
            ),
            title: card.holderName,
            line: getCardLine(card),
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: lines)),
        ],
      ),
    );
  }
}

class ResidentsCardsScreen extends StatelessWidget {
  const ResidentsCardsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.residentsCardsActive.tr(),
        LocaleKeys.residentsCardsLostReports.tr(),
        LocaleKeys.residentsCardsBlocked.tr(),
      ];

  List<ResidentsCardEntity> get _cards => [
        ResidentsCardEntity(
          id: 'omar-card',
          icon: AppIcons.creditCard,
          residentName: LocaleKeys.residentsSampleOmarName.tr(),
          line: LocaleKeys.residentsSampleAccessCardLine.tr(
              namedArgs: {'unit': LocaleKeys.residentsSampleVilla27Short.tr()}),
        ),
        ResidentsCardEntity(
          id: 'mona-card',
          icon: AppIcons.smartphone,
          residentName: LocaleKeys.residentsSampleMonaName.tr(),
          line: LocaleKeys.residentsSamplePhoneCardLine
              .tr(namedArgs: {'unit': LocaleKeys.residentsSampleFlat8a.tr()}),
        ),
        ResidentsCardEntity(
          id: 'karim-fob',
          icon: AppIcons.keyRound,
          residentName: LocaleKeys.residentsSampleKarimName.tr(),
          line: LocaleKeys.residentsSampleFobLine.tr(
              namedArgs: {'unit': LocaleKeys.residentsSampleFlat5bShort.tr()}),
        ),
        ResidentsCardEntity(
          id: 'sara-card',
          icon: AppIcons.creditCard,
          residentName: LocaleKeys.residentsSampleSaraName.tr(),
          line: LocaleKeys.residentsSampleAccessCardLine
              .tr(namedArgs: {'unit': LocaleKeys.residentsSampleFlat4a.tr()}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsMoreCards.tr()),
      body: ResidentsCardsBody(
        filters: _filters,
        cards: _cards,
        onCardPressed: (card) =>
            context.push(ResidentsRoutes.blockCard(card.id)),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsCardsIssue.tr(),
          icon: AppIcons.plus,
          onPressed: () => context.push(ResidentsRoutes.issueCard),
        ),
      ),
    );
  }
}

class ResidentsComplaintScreen extends StatelessWidget {
  const ResidentsComplaintScreen({super.key, required this.complaintId});

  final String complaintId;

  List<ResidentsChatMessageEntity> get _messages => [
        ResidentsChatMessageEntity(
          text: LocaleKeys.residentsSampleMessage1.tr(),
          time: LocaleKeys.residentsSampleTuesdayAt
              .tr(namedArgs: {'time': formatClock('01:10')}),
          isFromStaff: false,
        ),
        ResidentsChatMessageEntity(
          text: LocaleKeys.residentsSampleMessage2.tr(),
          time: LocaleKeys.residentsSampleTuesdayAt
              .tr(namedArgs: {'time': formatClock('09:30')}),
          isFromStaff: true,
        ),
        ResidentsChatMessageEntity(
          text: LocaleKeys.residentsSampleMessage3.tr(),
          time: LocaleKeys.residentsSampleYesterdayAt
              .tr(namedArgs: {'time': formatClock('00:45')}),
          isFromStaff: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsComplaintTitle.tr()),
      body: ResidentsComplaintBody(
        statusIcon: AppIcons.volume2,
        statusLabel: LocaleKeys.residentsComplaintsOpen.tr(),
        title: LocaleKeys.residentsSampleNoiseTitle.tr(),
        from: LocaleKeys.residentsComplaintsFrom.tr(
            namedArgs: {'name': LocaleKeys.residentsSampleLostCardLine.tr()}),
        messages: _messages,
      ),
      pinned: AppPinnedActions(
        secondary: Center(
          child: AppTextLink(
              label: LocaleKeys.residentsComplaintCloseWithMessage.tr(),
              onPressed: () => context.pop()),
        ),
        primary: AppReplyBar(
          hint: LocaleKeys.residentsComplaintReplyHint.tr(),
          sendLabel: LocaleKeys.residentsComplaintSend.tr(),
        ),
      ),
    );
  }
}

class ResidentsComplaintsScreen extends StatelessWidget {
  const ResidentsComplaintsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.residentsComplaintsOpen.tr(),
        LocaleKeys.residentsComplaintsClosed.tr()
      ];

  String _from(String name) =>
      LocaleKeys.residentsComplaintsFrom.tr(namedArgs: {'name': name});

  List<ResidentsComplaintEntity> get _complaints => [
        ResidentsComplaintEntity(
          id: 'night-noise',
          icon: AppIcons.volume2,
          title: LocaleKeys.residentsSampleNoiseTitle.tr(),
          from: _from(LocaleKeys.residentsSampleLostCardLine.tr()),
          time: LocaleKeys.residentsSampleTwoDaysAgo.tr(),
        ),
        ResidentsComplaintEntity(
          id: 'dog',
          icon: AppIcons.dog,
          title: LocaleKeys.residentsSampleDogTitle.tr(),
          from: _from(LocaleKeys.residentsSampleOmarUnit.tr()),
          time: LocaleKeys.residentsSampleYesterday.tr(),
        ),
        ResidentsComplaintEntity(
          id: 'garage-car',
          icon: AppIcons.car,
          title: LocaleKeys.residentsSampleCarTitle.tr(),
          from: _from(LocaleKeys.residentsSampleHalaUnit.tr()),
          time: LocaleKeys.commonToday.tr(),
        ),
        ResidentsComplaintEntity(
          id: 'rubbish',
          icon: AppIcons.trash2,
          title: LocaleKeys.residentsSampleTrashTitle.tr(),
          from: _from(LocaleKeys.residentsSampleKarimUnit.tr()),
          time: LocaleKeys.commonToday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: ResidentsComplaintsBody(
        filters: _filters,
        complaints: _complaints,
        onComplaintPressed: (complaint) =>
            context.push(ResidentsRoutes.complaint(complaint.id)),
      ),
    );
  }
}

class ResidentsEditRuleScreen extends StatelessWidget {
  const ResidentsEditRuleScreen({super.key, required this.ruleId});

  final String ruleId;

  List<String> get _durations => [
        LocaleKeys.residentsRulesHours4.tr(),
        LocaleKeys.residentsRulesHours8.tr(),
        LocaleKeys.residentsRulesHours12.tr(),
        LocaleKeys.residentsRulesFullDay.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRulesEditTitle.tr()),
      body: ResidentsEditRuleBody(
        fromTime: '08:00',
        toTime: '00:00',
        durations: _durations,
        initialDurationIndex: 2,
        impactLine: LocaleKeys.residentsRulesImpactLine.tr(
          namedArgs: {'new': formatClock('00:00'), 'old': formatClock('02:00')},
        ),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRulesSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsIdReviewScreen extends StatelessWidget {
  const ResidentsIdReviewScreen({super.key, required this.registrationId});

  final String registrationId;

  List<String> get _sides => [
        LocaleKeys.residentsIdReviewFront.tr(),
        LocaleKeys.residentsIdReviewBack.tr()
      ];

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.user,
          label: LocaleKeys.residentsIdReviewName.tr(),
          value: LocaleKeys.residentsRegistrationMatched.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.calendar,
          label: LocaleKeys.residentsIdReviewBirthDate.tr(),
          value: LocaleKeys.residentsRegistrationMatched.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.calendarCheck,
          label: LocaleKeys.residentsIdReviewValidity.tr(),
          value: LocaleKeys.residentsIdReviewValidUntil
              .tr(namedArgs: {'year': ltrIsolate('2029')}),
        ),
        AppInfoLineData(
          icon: AppIcons.idCard,
          label: LocaleKeys.residentsRegistrationNationalId.tr(),
          value: LocaleKeys.residentsRegistrationNotMatched.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow:
          AppBackRow(title: LocaleKeys.residentsRegistrationReviewCard.tr()),
      body: ResidentsIdReviewBody(sides: _sides, facts: _facts),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsIdReviewHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsIdReviewReject.tr(),
          icon: AppIcons.x,
          onPressed: () => context.push(ResidentsRoutes.reject(registrationId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsIdReviewActivate.tr(),
          icon: AppIcons.userCheck,
          onPressed: () => context.go(ResidentsRoutes.inbox),
        ),
      ),
    );
  }
}

class ResidentsInboxCategoryPage extends StatelessWidget {
  const ResidentsInboxCategoryPage({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResidentsInboxCategoryCubit(
        serviceLocator<GetResidentsInbox>(),
        serviceLocator<DecideHouseholdMember>(),
        compoundId: StaffCompound.id ?? 0,
        kind: kind,
      )..getRows(),
      child: ResidentsInboxCategoryScreen(kind: kind),
    );
  }
}

class ResidentsInboxCategoryScreen extends StatelessWidget {
  const ResidentsInboxCategoryScreen({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResidentsInboxCategoryCubit,
        ResidentsInboxCategoryState>(
      listener: (context, state) {
        if (state is ResidentsInboxCategoryDecisionFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is ResidentsInboxCategoryDecisionSuccessState) {
          context.showAppMessage(state.isApproved
              ? LocaleKeys.residentsBackendHouseholdApproved.tr()
              : LocaleKeys.residentsBackendHouseholdRejected.tr());
          context.read<ResidentsInboxCategoryCubit>().getRows();
        }
      },
      child: AppScaffold(
        backRow: AppBackRow(title: getInboxCategoryTitle(kind)),
        body: ResidentsInboxCategoryViewBody(kind: kind),
      ),
    );
  }
}

class ResidentsInboxCategoryViewBody extends StatelessWidget {
  const ResidentsInboxCategoryViewBody({super.key, required this.kind});

  final String kind;

  Future<void> _openRow(
      BuildContext context, ResidentsInboxRowEntity row) async {
    final cubit = context.read<ResidentsInboxCategoryCubit>();
    if (row.kind == 'household_member') {
      final item = ResidentsBackend.itemOf(row);
      final isApproved = await showAppConfirmSheet(
        context,
        icon: AppIcons.userPlus,
        title: item.title,
        message: item.line,
        confirmLabel: LocaleKeys.residentsTenantRequestApprove.tr(),
        confirmIcon: AppIcons.check,
        cancelLabel: LocaleKeys.residentsIdReviewReject.tr(),
      );
      await cubit.putHouseholdMemberDecision(
          invitationId: row.id, isApproved: isApproved);
      return;
    }
    final route = switch (row.kind) {
      'tenant_request' => ResidentsRoutes.tenantRequest(row.id),
      'listing' => ResidentsRoutes.ad(row.id),
      _ => ResidentsRoutes.registration(row.id),
    };
    await context.push(route);
    await cubit.getRows();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResidentsInboxCategoryCubit,
        ResidentsInboxCategoryState>(
      builder: (context, state) => switch (state) {
        ResidentsInboxCategoryInitialState() ||
        ResidentsInboxCategoryLoadingState() =>
          const AppStatusBody.loading(),
        ResidentsInboxCategoryFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.wifiOff,
            title: LocaleKeys.residentsBackendInboxCategoryFailed.tr(),
            line: message,
          ),
        ResidentsInboxCategoryEmptyState() => AppStatusBody.message(
            icon: getInboxCategoryIcon(kind),
            title: LocaleKeys.residentsBackendInboxCategoryEmpty.tr(),
            line: LocaleKeys.residentsBackendInboxCategoryEmptyLine.tr(),
          ),
        _ => Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSpacedColumn(
              children: [
                for (final row in state.rows)
                  () {
                    final item = ResidentsBackend.itemOf(row);
                    return AppListRowCard(
                      icon: item.icon,
                      title: item.title,
                      subtitle: item.line,
                      trailing: AppRowTimeTrailing(time: item.time),
                      onTap: () => _openRow(context, row),
                    );
                  }(),
              ],
            ),
          ),
      },
    );
  }
}

class ResidentsInboxScreen extends StatelessWidget {
  const ResidentsInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: ResidentsInboxBody(
        staffName: LocaleKeys.rolesResidentsStaff.tr(),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesResidentsTitle.tr(),
            'post': LocaleKeys.rolesResidentsPost.tr()
          },
        ),
        toReviewCount: 2,
        openComplaintsCount: 5,
        categories: getResidentsInboxCategories(const []),
        onOpenComplaintsPressed: () => context.go(ResidentsRoutes.complaints),
      ),
    );
  }
}

class ResidentsIssueCardScreen extends StatelessWidget {
  const ResidentsIssueCardScreen({super.key});

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.smartphone,
          title: LocaleKeys.residentsIssueCardPhone.tr(),
          line: LocaleKeys.residentsIssueCardPhoneLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.creditCard,
          title: LocaleKeys.residentsIssueCardCard.tr(),
          line: LocaleKeys.residentsIssueCardCardLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.keyRound,
          title: LocaleKeys.residentsIssueCardFob.tr(),
          line: LocaleKeys.residentsIssueCardFobLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsCardsIssue.tr()),
      body: ResidentsIssueCardBody(
          initialResident: LocaleKeys.residentsSampleLostCardLine.tr(),
          types: _types),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsIssueCardHint
            .tr(namedArgs: {'name': LocaleKeys.residentsSampleMonaName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsIssueCardActivate.tr(),
          icon: AppIcons.badgeCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsListScreen extends StatelessWidget {
  const ResidentsListScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.residentsListOwners.tr(),
        LocaleKeys.residentsListTenants.tr(),
        LocaleKeys.residentsListCompanies.tr(),
      ];

  List<ResidentsPersonEntity> get _residents => [
        ResidentsPersonEntity(
          id: 'omar-hassan',
          letter: LocaleKeys.residentsSampleOmarLetter.tr(),
          name: LocaleKeys.residentsSampleOmarName.tr(),
          line: LocaleKeys.residentsSampleOmarLine.tr(),
        ),
        ResidentsPersonEntity(
          id: 'mona-saeed',
          letter: LocaleKeys.residentsSampleMonaLetter.tr(),
          name: LocaleKeys.residentsSampleMonaName.tr(),
          line: LocaleKeys.residentsSampleMonaLine.tr(),
        ),
        ResidentsPersonEntity(
          id: 'karim-adel',
          letter: LocaleKeys.residentsSampleKarimLetter.tr(),
          name: LocaleKeys.residentsSampleKarimName.tr(),
          line: LocaleKeys.residentsSampleKarimLine.tr(),
        ),
        ResidentsPersonEntity(
          id: 'sara-fahmy',
          letter: LocaleKeys.residentsSampleSaraLetter.tr(),
          name: LocaleKeys.residentsSampleSaraName.tr(),
          line: LocaleKeys.residentsSampleSaraLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: ResidentsListBody(
          filters: _filters,
          residents: _residents,
          onResidentPressed: (resident) =>
              context.push(ResidentsRoutes.resident(resident.id))),
    );
  }
}

class ResidentsMoreScreen extends StatelessWidget {
  const ResidentsMoreScreen({super.key});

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
      body: ResidentsMoreBody(
        onCardsPressed: () => context.push(ResidentsRoutes.cards),
        onVisitorRulesPressed: () => context.push(ResidentsRoutes.rules),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}

class ResidentsOwnerRecordScreen extends StatelessWidget {
  const ResidentsOwnerRecordScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final addedOn = LocaleKeys.residentsRecordAddedOn
        .tr(namedArgs: {'date': LocaleKeys.residentsSampleJan12.tr()});
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRecordOwnerTitle.tr()),
      body: ResidentsRecordBodyWidget(
        letter: LocaleKeys.residentsSampleNaderLetter.tr(),
        name: LocaleKeys.residentsSampleNaderName.tr(),
        line: LocaleKeys.residentsSampleNaderOwnerLine.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRecordEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('4417')}),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.residentsRegistrationPhone.tr(),
            value: formatPhone('01001234567'),
          ),
          AppInfoLineData(
            icon: AppIcons.fileText,
            label: LocaleKeys.residentsRecordOwnershipDeed.tr(),
            value: LocaleKeys.residentsSampleFromDeveloper.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.residentsRecordHandoverDate.tr(),
            value: LocaleKeys.residentsSampleJan12.tr(),
          ),
        ],
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdFront.tr(),
            status: addedOn,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdBack.tr(),
            status: addedOn,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.fileText,
            name: LocaleKeys.residentsRecordSaleContract.tr(),
            status: LocaleKeys.residentsSampleDeveloperPages.tr(),
            isAttached: true,
          ),
        ],
      ),
    );
  }
}

class ResidentsPermissionsScreen extends StatelessWidget {
  const ResidentsPermissionsScreen({super.key, required this.residentId});

  final String residentId;

  List<ResidentsPermissionEntity> get _permissions => [
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsPermissionsIssuePasses.tr(),
          line: LocaleKeys.residentsPermissionsIssuePassesLine.tr(),
          isAllowed: true,
        ),
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsRestrictAddFamily.tr(),
          line: LocaleKeys.residentsPermissionsAddFamilyLine.tr(),
          isAllowed: true,
        ),
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsRestrictFacilityBooking.tr(),
          line: LocaleKeys.residentsPermissionsBookingLine.tr(),
          isAllowed: true,
        ),
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsRestrictRegisterCars.tr(),
          line: LocaleKeys.residentsPermissionsCarsLine.tr(),
          isAllowed: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final name = LocaleKeys.residentsSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsPermissionsTitle.tr()),
      body: ResidentsPermissionsBody(
        letter: LocaleKeys.residentsSampleOmarLetter.tr(),
        name: name,
        line: LocaleKeys.residentsSampleOmarLine.tr(),
        permissions: _permissions,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.residentsPermissionsHint.tr(namedArgs: {'name': name}),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsPermissionsSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsRegistrationScreen extends StatelessWidget {
  const ResidentsRegistrationScreen({super.key, required this.registrationId});

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRegistrationTitle.tr()),
      body: ResidentsProfileBodyWidget(
        letter: LocaleKeys.residentsSampleYoussefLetter.tr(),
        name: LocaleKeys.residentsSampleYoussefName.tr(),
        line: LocaleKeys.residentsRegistrationWantsOwner
            .tr(namedArgs: {'unit': LocaleKeys.residentsSampleVilla31.tr()}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.ticket,
            label: LocaleKeys.residentsRegistrationInviteCode.tr(),
            value: LocaleKeys.residentsRegistrationMatched.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRegistrationNotMatched.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.residentsRegistrationOtherAccount.tr(),
            value: LocaleKeys.residentsRegistrationNone.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.residentsRegistrationPhone.tr(),
            value: formatPhone('01123456789'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRegistrationHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsRegistrationRequestInfo.tr(),
          icon: AppIcons.messageCircle,
          onPressed: () {},
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRegistrationReviewCard.tr(),
          icon: AppIcons.idCard,
          onPressed: () =>
              context.push(ResidentsRoutes.idReview(registrationId)),
        ),
      ),
    );
  }
}

class ResidentsRejectScreen extends StatelessWidget {
  const ResidentsRejectScreen({super.key, required this.registrationId});

  final String registrationId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.imageOff,
          title: LocaleKeys.residentsRejectBlurry.tr(),
          line: LocaleKeys.residentsRejectBlurryLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.calendarX,
          title: LocaleKeys.residentsRejectExpired.tr(),
          line: LocaleKeys.residentsRejectExpiredLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.userX,
          title: LocaleKeys.residentsRejectMismatch.tr(),
          line: LocaleKeys.residentsRejectMismatchLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRejectTitle.tr()),
      body: ResidentsRejectBody(
          reasons: _reasons,
          initialMessage: LocaleKeys.residentsRejectBlurryMessage.tr()),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRejectHint.tr(
            namedArgs: {'name': LocaleKeys.residentsSampleYoussefName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRejectSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(ResidentsRoutes.inbox),
        ),
      ),
    );
  }
}

class ResidentsResidentScreen extends StatelessWidget {
  const ResidentsResidentScreen({super.key, required this.residentId});

  final String residentId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.users,
          label: LocaleKeys.residentsResidentFamily.tr(),
          value: LocaleKeys.residentsSampleFourMembers.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.car,
          label: LocaleKeys.residentsResidentCars.tr(),
          value: LocaleKeys.residentsSampleTwoCars.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.ticket,
          label: LocaleKeys.residentsResidentPasses.tr(),
          value: LocaleKeys.residentsSampleThreePasses.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.phone,
          label: LocaleKeys.residentsRegistrationPhone.tr(),
          value: formatPhone('01012345627'),
        ),
        AppInfoLineData(
          icon: AppIcons.wallet,
          label: LocaleKeys.residentsResidentDues.tr(),
          value: LocaleKeys.residentsRegistrationNone.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsResidentTitle.tr()),
      body: ResidentsProfileBodyWidget(
        letter: LocaleKeys.residentsSampleOmarLetter.tr(),
        name: LocaleKeys.residentsSampleOmarName.tr(),
        line: LocaleKeys.residentsSampleOmarLine.tr(),
        facts: _facts,
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsResidentRestrict.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.push(ResidentsRoutes.restrict(residentId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsResidentEditPermissions.tr(),
          icon: AppIcons.shield,
          onPressed: () =>
              context.push(ResidentsRoutes.permissions(residentId)),
        ),
      ),
    );
  }
}

class ResidentsRestrictScreen extends StatelessWidget {
  const ResidentsRestrictScreen({super.key, required this.residentId});

  final String residentId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.wallet,
          title: LocaleKeys.residentsRestrictUnpaid.tr(),
          line: LocaleKeys.residentsRestrictUnpaidLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.triangleAlert,
          title: LocaleKeys.residentsRestrictViolation.tr(),
          line: LocaleKeys.residentsRestrictViolationLine.tr(),
        ),
      ];

  List<String> get _services => [
        LocaleKeys.residentsRestrictVisitorPasses.tr(),
        LocaleKeys.residentsRestrictFacilityBooking.tr(),
        LocaleKeys.residentsRestrictAddFamily.tr(),
        LocaleKeys.residentsRestrictRegisterCars.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsResidentRestrict.tr()),
      body: ResidentsRestrictBody(
        letter: LocaleKeys.residentsSampleOmarLetter.tr(),
        name: LocaleKeys.residentsSampleOmarName.tr(),
        line: LocaleKeys.residentsSampleOmarLine.tr(),
        reasons: _reasons,
        services: _services,
        initialServices: const {0, 1},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRestrictHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsResidentRestrict.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsRulesScreen extends StatelessWidget {
  const ResidentsRulesScreen({super.key});

  List<ResidentsRuleEntity> get _rules => [
        ResidentsRuleEntity(
          id: 'visitors',
          icon: AppIcons.users,
          title: LocaleKeys.residentsRulesVisitors.tr(),
          line: LocaleKeys.residentsRulesVisitorsLine
              .tr(namedArgs: {'from': formatClock('08:00')}),
        ),
        ResidentsRuleEntity(
          id: 'workers',
          icon: AppIcons.hardHat,
          title: LocaleKeys.residentsRulesWorkers.tr(),
          line: formatTimeRange('07:00', '19:00'),
        ),
        ResidentsRuleEntity(
          id: 'delivery',
          icon: AppIcons.package,
          title: LocaleKeys.residentsRulesDelivery.tr(),
          line: LocaleKeys.residentsRulesAllDay.tr(),
        ),
        ResidentsRuleEntity(
          id: 'blocked-days',
          icon: AppIcons.calendarX,
          title: LocaleKeys.residentsRulesBlockedDays.tr(),
          line: LocaleKeys.residentsRegistrationNone.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsMoreVisitorRules.tr()),
      body: ResidentsRulesBody(
        rules: _rules,
        onRulePressed: (rule) {
          if (rule.id == 'visitors') {
            context.push(ResidentsRoutes.editRule(rule.id));
          }
        },
      ),
    );
  }
}

class ResidentsSearchPage extends StatelessWidget {
  const ResidentsSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResidentsSearchCubit(
        serviceLocator<SearchCompoundResidents>(),
        compoundId: StaffCompound.id ?? 0,
      )..getResidents(),
      child: const ResidentsSearchScreen(),
    );
  }
}

class ResidentsSearchScreen extends StatelessWidget {
  const ResidentsSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      hasTabBar: true,
      body: ResidentsSearchViewBody(),
    );
  }
}

class ResidentsSearchViewBody extends StatelessWidget {
  const ResidentsSearchViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResidentsSearchCubit>();
    final languageCode = context.locale.languageCode;
    return BlocBuilder<ResidentsSearchCubit, ResidentsSearchState>(
      builder: (context, state) {
        final shownRows = getResidentsOfFilter(state.rows, state.filterIndex);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ResidentsListBody(
              filters: [
                LocaleKeys.commonAll.tr(),
                LocaleKeys.residentsListOwners.tr(),
                LocaleKeys.residentsListTenants.tr(),
                LocaleKeys.residentsListCompanies.tr(),
              ],
              searchController: cubit.searchController,
              onSearchChanged: (_) => cubit.getResidents(),
              initialFilterIndex: state.filterIndex,
              onFilterSelected: cubit.selectFilter,
              residents: [
                for (final row in shownRows)
                  ResidentsPersonEntity(
                    id: '${row.profileId}',
                    letter: '',
                    name: row.displayName(languageCode),
                    line: [row.unitName, row.role]
                        .whereType<String>()
                        .where((part) => part.isNotEmpty)
                        .join('، '),
                  ),
              ],
              onResidentPressed: (person) =>
                  context.push(ResidentsRoutes.resident(person.id)),
            ),
            switch (state) {
              ResidentsSearchInitialState() || ResidentsSearchLoadingState() =>
                const AppStatusBody.loading(),
              ResidentsSearchFailureState(:final message) =>
                AppStatusBody.message(
                  icon: AppIcons.wifiOff,
                  title: LocaleKeys.residentsBackendNoResidents.tr(),
                  line: message,
                ),
              ResidentsSearchNeedsMoreLettersState() => AppStatusBody.message(
                  icon: AppIcons.search,
                  title: LocaleKeys.residentsBackendSearchMoreLetters.tr(),
                  line: '',
                ),
              _ when shownRows.isEmpty => AppStatusBody.message(
                  icon: AppIcons.users,
                  title: LocaleKeys.residentsBackendNoResidents.tr(),
                  line: '',
                ),
              _ => const SizedBox.shrink(),
            },
          ],
        );
      },
    );
  }
}

class ResidentsSuspendScreen extends StatelessWidget {
  const ResidentsSuspendScreen({super.key, required this.unitId});

  final String unitId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.paintRoller,
          title: LocaleKeys.residentsSuspendFinishing.tr(),
          line: LocaleKeys.residentsSuspendFinishingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.scale,
          title: LocaleKeys.residentsSuspendDispute.tr(),
          line: LocaleKeys.residentsSuspendDisputeLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.building2,
          title: LocaleKeys.residentsSuspendUnsold.tr(),
          line: LocaleKeys.residentsSuspendUnsoldLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitSuspend.tr()),
      body: ResidentsSuspendBody(
        unitName: LocaleKeys.residentsSampleFlat9d.tr(),
        unitLine: LocaleKeys.residentsSampleFlat9dLineOwner.tr(),
        reasons: _reasons,
        fromDate: LocaleKeys.commonToday.tr(),
        toDate: LocaleKeys.residentsSampleNov30.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsSuspendHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsUnitSuspend.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsTenantRecordScreen extends StatelessWidget {
  const ResidentsTenantRecordScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final addedOn = LocaleKeys.residentsRecordAddedOn
        .tr(namedArgs: {'date': LocaleKeys.residentsSampleMar28.tr()});
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRecordTenantTitle.tr()),
      body: ResidentsRecordBodyWidget(
        letter: LocaleKeys.residentsSampleKarimLetter.tr(),
        name: LocaleKeys.residentsSampleKarimName.tr(),
        line: LocaleKeys.residentsSampleKarimTenantLine.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRecordEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('8821')}),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.residentsRegistrationPhone.tr(),
            value: formatPhone('01223344556'),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.residentsRecordLeasePeriod.tr(),
            value: LocaleKeys.residentsSampleLeaseRange.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.residentsRecordFamilyMembers.tr(),
            value: LocaleKeys.residentsSampleThreeMembers.tr(),
          ),
        ],
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdFront.tr(),
            status: addedOn,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdBack.tr(),
            status: addedOn,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.fileText,
            name: LocaleKeys.residentsRecordLeaseContract.tr(),
            status: LocaleKeys.residentsSampleSignedByBoth.tr(),
            isAttached: true,
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRecordTenantHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRecordEndLease.tr(),
          icon: AppIcons.logOut,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class ResidentsTenantRequestScreen extends StatelessWidget {
  const ResidentsTenantRequestScreen({super.key, required this.requestId});

  final String requestId;

  List<ResidentsDocumentEntity> _documents(bool isLeaseAttached) {
    final sentByOwner = LocaleKeys.residentsTenantRequestSentByOwner.tr();
    return [
      ResidentsDocumentEntity(
        icon: AppIcons.idCard,
        name: LocaleKeys.residentsRecordIdFront.tr(),
        status: sentByOwner,
        isAttached: true,
      ),
      ResidentsDocumentEntity(
        icon: AppIcons.idCard,
        name: LocaleKeys.residentsRecordIdBack.tr(),
        status: sentByOwner,
        isAttached: true,
      ),
      ResidentsDocumentEntity(
        icon: AppIcons.fileText,
        name: LocaleKeys.residentsRecordLeaseContract.tr(),
        status: isLeaseAttached
            ? LocaleKeys.residentsTransferCapturedNow.tr()
            : LocaleKeys.residentsTenantRequestNotUploaded.tr(),
        isAttached: isLeaseAttached,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppFlagScope(
      builder: (context, isLeaseAttached, onLeaseAttached) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsTenantRequestTitle.tr()),
        body: ResidentsRecordBodyWidget(
          letter: LocaleKeys.residentsSampleKarimLetter.tr(),
          name: LocaleKeys.residentsSampleKarimName.tr(),
          line: LocaleKeys.residentsTenantRequestNewTenantLine.tr(
            namedArgs: {'unit': LocaleKeys.residentsSampleFlat5bName.tr()},
          ),
          facts: [
            AppInfoLineData(
              icon: AppIcons.idCard,
              label: LocaleKeys.residentsRegistrationNationalId.tr(),
              value: LocaleKeys.residentsRecordEndsWith
                  .tr(namedArgs: {'digits': ltrIsolate('8821')}),
            ),
            AppInfoLineData(
              icon: AppIcons.calendar,
              label: LocaleKeys.residentsRecordLeasePeriod.tr(),
              value: LocaleKeys.residentsSampleLeaseRange.tr(),
            ),
            AppInfoLineData(
              icon: AppIcons.users,
              label: LocaleKeys.residentsRecordFamilyMembers.tr(),
              value: LocaleKeys.residentsSampleThreeMembers.tr(),
            ),
          ],
          documents: _documents(isLeaseAttached),
          onDocumentPressed: (document) {
            if (!document.isAttached) onLeaseAttached(true);
          },
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsTenantRequestHint.tr(
            namedArgs: {'name': LocaleKeys.residentsSampleNaderName.tr()},
          ),
          secondary: AppSecondaryButton(
            label: LocaleKeys.residentsTenantRequestRequestLease.tr(),
            icon: AppIcons.fileQuestion,
            onPressed: () => context.pop(),
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsTenantRequestApprove.tr(),
            icon: AppIcons.userCheck,
            onPressed: isLeaseAttached
                ? () => context.go(ResidentsRoutes.inbox)
                : null,
          ),
        ),
      ),
    );
  }
}

class ResidentsTransferBuyerScreen extends StatelessWidget {
  const ResidentsTransferBuyerScreen({super.key, required this.unitId});

  final String unitId;

  List<ResidentsDocumentEntity> _documents(bool isBackCaptured) => [
        ResidentsDocumentEntity(
          icon: AppIcons.idCard,
          name: LocaleKeys.residentsRecordIdFront.tr(),
          status: LocaleKeys.residentsTransferCapturedNow.tr(),
          isAttached: true,
        ),
        ResidentsDocumentEntity(
          icon: AppIcons.idCard,
          name: LocaleKeys.residentsRecordIdBack.tr(),
          status: isBackCaptured
              ? LocaleKeys.residentsTransferCapturedNow.tr()
              : LocaleKeys.residentsTransferNotCaptured.tr(),
          isAttached: isBackCaptured,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppFlagScope(
      builder: (context, isBackCaptured, onBackCaptured) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsUnitTransfer.tr()),
        body: ResidentsTransferBuyerBody(
          step: LocaleKeys.residentsTransferStep2.tr(),
          name: LocaleKeys.residentsSampleHishamName.tr(),
          nationalId: '29001150101234',
          phone: '01098765432',
          documents: _documents(isBackCaptured),
          onDocumentPressed: (document) {
            if (!document.isAttached) onBackCaptured(true);
          },
        ),
        pinned: AppPinnedActions(
          explanation: isBackCaptured
              ? null
              : LocaleKeys.residentsTransferBuyerHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsTransferNextContract.tr(),
            icon: forwardArrowIcon(context),
            onPressed: isBackCaptured
                ? () => context.push(ResidentsRoutes.transferContract(unitId))
                : null,
          ),
        ),
      ),
    );
  }
}

class ResidentsTransferContractScreen extends StatelessWidget {
  const ResidentsTransferContractScreen({super.key, required this.unitId});

  final String unitId;

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.fileSignature,
          title: LocaleKeys.residentsTransferSaleContract.tr(),
          line: LocaleKeys.residentsTransferSaleContractLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.building2,
          title: LocaleKeys.residentsTransferAssignment.tr(),
          line: LocaleKeys.residentsTransferAssignmentLine.tr(),
        ),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.repeat,
      title: LocaleKeys.residentsTransferConfirmTitle.tr(
        namedArgs: {
          'unit': LocaleKeys.residentsSampleFlat5bName.tr(),
          'name': LocaleKeys.residentsSampleHishamName.tr()
        },
      ),
      message: LocaleKeys.residentsTransferConfirmLine.tr(
        namedArgs: {
          'date': LocaleKeys.residentsSampleNov1.tr(),
          'seller': LocaleKeys.residentsSampleNaderName.tr(),
          'tenant': LocaleKeys.residentsSampleKarimName.tr(),
        },
      ),
      confirmLabel: LocaleKeys.residentsTransferConfirm.tr(),
      confirmIcon: AppIcons.check,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) {
      context.go(ResidentsRoutes.unit(unitId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitTransfer.tr()),
      body: ResidentsTransferContractBody(
        step: LocaleKeys.residentsTransferStep3.tr(),
        types: _types,
        date: LocaleKeys.residentsSampleNov1.tr(),
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.fileText,
            name: LocaleKeys.residentsRecordSaleContract.tr(),
            status: LocaleKeys.residentsTransferContractCaptured.tr(),
            isAttached: true,
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsTransferContractHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsTransferReview.tr(),
          icon: AppIcons.listChecks,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}

class ResidentsTransferSellerScreen extends StatelessWidget {
  const ResidentsTransferSellerScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final onFile = LocaleKeys.residentsTransferOnFile.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitTransfer.tr()),
      body: ResidentsRecordBodyWidget(
        header: ResidentsTransferStepHeaderWidget(
          step: LocaleKeys.residentsTransferStep1.tr(),
          title: LocaleKeys.residentsTransferSeller.tr(),
        ),
        letter: LocaleKeys.residentsSampleNaderLetter.tr(),
        name: LocaleKeys.residentsSampleNaderName.tr(),
        line: LocaleKeys.residentsTransferCurrentOwnerLine
            .tr(namedArgs: {'unit': LocaleKeys.residentsSampleFlat5bName.tr()}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRecordEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('4417')}),
          ),
          AppInfoLineData(
            icon: AppIcons.badgeCheck,
            label: LocaleKeys.residentsTransferClearance.tr(),
            value: LocaleKeys.residentsTransferNoDues.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.keyRound,
            label: LocaleKeys.residentsTransferCurrentTenant.tr(),
            value: LocaleKeys.residentsSampleKarimName.tr(),
          ),
        ],
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdFront.tr(),
            status: onFile,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdBack.tr(),
            status: onFile,
            isAttached: true,
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsTransferSellerHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsTransferNextBuyer.tr(),
          icon: forwardArrowIcon(context),
          onPressed: () => context.push(ResidentsRoutes.transferBuyer(unitId)),
        ),
      ),
    );
  }
}

class ResidentsUnitScreen extends StatelessWidget {
  const ResidentsUnitScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitTitle.tr()),
      body: ResidentsUnitBody(
        statusLabel: LocaleKeys.residentsUnitsRented.tr(),
        name: LocaleKeys.residentsSampleFlat5b.tr(),
        place: LocaleKeys.residentsSampleFlat5bPlace.tr(),
        owner: ResidentsPersonEntity(
          id: 'nader-selim',
          letter: LocaleKeys.residentsSampleNaderLetter.tr(),
          name: LocaleKeys.residentsUnitOwnerLine.tr(
              namedArgs: {'name': LocaleKeys.residentsSampleNaderName.tr()}),
          line: LocaleKeys.residentsSampleNaderUnitLine.tr(),
        ),
        tenant: ResidentsPersonEntity(
          id: 'karim-adel',
          letter: LocaleKeys.residentsSampleKarimLetter.tr(),
          name: LocaleKeys.residentsUnitTenantLine.tr(
              namedArgs: {'name': LocaleKeys.residentsSampleKarimName.tr()}),
          line: LocaleKeys.residentsSampleKarimUnitLine.tr(),
        ),
        facts: [
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.residentsUnitRegisteredResidents.tr(),
            value: LocaleKeys.residentsSampleThreeMembers.tr(),
          ),
        ],
        onOwnerPressed: () => context.push(ResidentsRoutes.owner(unitId)),
        onTenantPressed: () => context.push(ResidentsRoutes.tenant(unitId)),
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsUnitSuspend.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.push(ResidentsRoutes.suspend(unitId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsUnitTransfer.tr(),
          icon: AppIcons.repeat,
          onPressed: () => context.push(ResidentsRoutes.transfer(unitId)),
        ),
      ),
    );
  }
}

class ResidentsUnitSuspensionPage extends StatelessWidget {
  const ResidentsUnitSuspensionPage(
      {super.key, required this.unitId, this.unitRow});

  final int unitId;
  final UnitRowEntity? unitRow;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResidentsUnitSuspensionCubit(
        serviceLocator<GetUnitActiveSuspensionUseCase>(),
        serviceLocator<SuspendUnit>(),
        serviceLocator<LiftUnitSuspension>(),
        unitId: unitId,
        today: DateUtils.dateOnly(DateTime.now()),
      )..getActiveSuspension(),
      child: ResidentsUnitSuspensionScreen(unitId: unitId, unitRow: unitRow),
    );
  }
}

class ResidentsUnitSuspensionScreen extends StatelessWidget {
  const ResidentsUnitSuspensionScreen(
      {super.key, required this.unitId, this.unitRow});

  final int unitId;
  final UnitRowEntity? unitRow;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    return BlocConsumer<ResidentsUnitSuspensionCubit,
        ResidentsUnitSuspensionState>(
      listener: (context, state) {
        if (state is ResidentsUnitSuspensionSaveFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is ResidentsUnitSuspensionSaveSuccessState) {
          context.showAppMessage(state.isLifted
              ? LocaleKeys.residentsBackendSuspensionLifted.tr()
              : LocaleKeys.residentsBackendUnitSuspended.tr());
          context.pop(true);
        }
      },
      builder: (context, state) {
        final activeSuspension = state.activeSuspension;
        final isBusy = state is ResidentsUnitSuspensionSaveLoadingState;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.residentsUnitSuspend.tr()),
          body: ResidentsUnitSuspensionViewBody(unitId: unitId, unitRow: unitRow),
          pinned: state is ResidentsUnitSuspensionSuccessState ||
                  state is ResidentsUnitSuspensionSaveLoadingState ||
                  state is ResidentsUnitSuspensionSaveFailureState
              ? AppPinnedActions(
                  explanation: LocaleKeys.residentsSuspendHint.tr(),
                  secondary: activeSuspension == null
                      ? null
                      : AppSecondaryButton(
                          label: LocaleKeys.residentsBackendLiftSuspension.tr(),
                          icon: AppIcons.check,
                          onPressed: isBusy
                              ? null
                              : () => cubit
                                  .deleteUnitSuspension(activeSuspension.id),
                        ),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.residentsUnitSuspend.tr(),
                    icon: AppIcons.circlePause,
                    isLoading: isBusy,
                    onPressed: cubit.postUnitSuspension,
                  ),
                )
              : null,
        );
      },
    );
  }
}

class ResidentsUnitSuspensionViewBody extends StatelessWidget {
  const ResidentsUnitSuspensionViewBody(
      {super.key, required this.unitId, this.unitRow});

  final int unitId;
  final UnitRowEntity? unitRow;

  Future<void> _pickStartsOn(BuildContext context) async {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.startsOn,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365 * 3)),
    );
    if (picked != null) cubit.putStartsOn(picked);
  }

  Future<void> _pickEndsOn(BuildContext context) async {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    final startsOn = cubit.state.startsOn;
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.endsOn ?? startsOn,
      firstDate: startsOn,
      lastDate: startsOn.add(const Duration(days: 365 * 5)),
    );
    cubit.putEndsOn(picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    return BlocBuilder<ResidentsUnitSuspensionCubit,
        ResidentsUnitSuspensionState>(
      builder: (context, state) => switch (state) {
        ResidentsUnitSuspensionInitialState() ||
        ResidentsUnitSuspensionLoadingState() =>
          const AppStatusBody.loading(),
        ResidentsUnitSuspensionFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.residentsUnitSuspend.tr(),
            line: message,
          ),
        _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.activeSuspension case final suspension?) ...[
                Padding(
                  padding: AppSpace.screenHorizontal,
                  child: AppListRowCard(
                    icon: AppIcons.circlePause,
                    title: getUnitSuspensionLine(suspension),
                    showsChevron: false,
                  ),
                ),
                Gap.h12,
              ],
              ResidentsSuspendBody(
                unitName: unitRow?.name ?? '#$unitId',
                unitLine: unitRow?.primaryResident ?? '',
                reasons: [
                  AppChoiceData(
                    icon: AppIcons.paintRoller,
                    title: LocaleKeys.residentsSuspendFinishing.tr(),
                    line: LocaleKeys.residentsSuspendFinishingLine.tr(),
                  ),
                  AppChoiceData(
                    icon: AppIcons.scale,
                    title: LocaleKeys.residentsSuspendDispute.tr(),
                    line: LocaleKeys.residentsSuspendDisputeLine.tr(),
                  ),
                  AppChoiceData(
                    icon: AppIcons.building2,
                    title: LocaleKeys.residentsSuspendUnsold.tr(),
                    line: LocaleKeys.residentsSuspendUnsoldLine.tr(),
                  ),
                ],
                fromDate: cubit.fromController.text,
                toDate: cubit.toController.text,
                initialReasonIndex: state.kindIndex,
                onReasonSelected: cubit.selectKind,
                fromController: cubit.fromController,
                toController: cubit.toController,
                toHint: LocaleKeys.residentsBackendSuspendOpenEnded.tr(),
                onFromPressed: () => _pickStartsOn(context),
                onToPressed: () => _pickEndsOn(context),
              ),
            ],
          ),
      },
    );
  }
}

class ResidentsUnitsScreen extends StatelessWidget {
  const ResidentsUnitsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.residentsUnitsOccupied.tr(),
        LocaleKeys.residentsUnitsRented.tr(),
        LocaleKeys.residentsUnitsVacant.tr(),
        LocaleKeys.residentsUnitsSuspended.tr(),
      ];

  List<ResidentsUnitEntity> get _units => [
        ResidentsUnitEntity(
          id: 'villa-27',
          icon: AppIcons.house,
          name: LocaleKeys.residentsSampleVilla27.tr(),
          line: LocaleKeys.residentsSampleVilla27Line.tr(),
        ),
        ResidentsUnitEntity(
          id: 'flat-5b',
          icon: AppIcons.building,
          name: LocaleKeys.residentsSampleFlat5b.tr(),
          line: LocaleKeys.residentsSampleFlat5bLine.tr(),
        ),
        ResidentsUnitEntity(
          id: 'villa-31',
          icon: AppIcons.house,
          name: LocaleKeys.residentsSampleVilla31Unit.tr(),
          line: LocaleKeys.residentsSampleVilla31Line.tr(),
        ),
        ResidentsUnitEntity(
          id: 'flat-9d',
          icon: AppIcons.building,
          name: LocaleKeys.residentsSampleFlat9d.tr(),
          line: LocaleKeys.residentsSampleFlat9dLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: ResidentsUnitsBody(
        filters: _filters,
        units: _units,
        onUnitPressed: (unit) => context.push(ResidentsRoutes.unit(unit.id)),
      ),
    );
  }
}

class StaffResidentsCardsScreen extends StatelessWidget {
  const StaffResidentsCardsScreen({super.key});

  static const List<String> _filters = ['active', 'lost_reports', 'blocked'];

  static ResultFuture<Map<String, List<ResidentCardRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in _filters)
            serviceLocator<GetResidentCards>()(
              GetResidentCardsParams(compoundId: compoundId, filter: filter),
            ),
        ]);
        final lists = <String, List<ResidentCardRowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[_filters[i]] = results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsMoreCards.tr());
    final filterLabels = [
      LocaleKeys.residentsCardsActive.tr(),
      LocaleKeys.residentsCardsLostReports.tr(),
      LocaleKeys.residentsCardsBlocked.tr(),
    ];
    return AppLoadView<Map<String, List<ResidentCardRowEntity>>>(
      load: _loadAll,
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final cards =
                lists[_filters[filterIndex]] ?? const <ResidentCardRowEntity>[];
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResidentsCardsBody(
                    filters: [
                      for (var i = 0; i < _filters.length; i++)
                        '${filterLabels[i]} ${ltrIsolate('${(lists[_filters[i]] ?? const []).length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    statusLabel: filterLabels[filterIndex],
                    cards: [
                      for (final card in cards)
                        ResidentsCardEntity(
                          id: card.credentialId,
                          icon: getCardIcon(card.kind),
                          residentName: card.holderName,
                          line: getCardLine(card),
                        ),
                    ],
                    onCardPressed: (card) async {
                      await context.push(
                        ResidentsRoutes.cardDetail(card.id),
                        extra: cards
                            .firstWhere((row) => row.credentialId == card.id),
                      );
                      await reload();
                    },
                  ),
                  if (cards.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.creditCard,
                      title: LocaleKeys.residentsBackendNoCards.tr(),
                      line: '',
                    ),
                ],
              ),
              pinned: AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.residentsCardsIssue.tr(),
                  icon: AppIcons.plus,
                  onPressed: () async {
                    await context.push(ResidentsRoutes.issueCard);
                    await reload();
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffResidentsBlockCardScreen extends StatefulWidget {
  const StaffResidentsBlockCardScreen({
    super.key,
    required this.credentialId,
    this.card,
  });

  final String credentialId;
  final ResidentCardRowEntity? card;

  @override
  State<StaffResidentsBlockCardScreen> createState() =>
      _StaffResidentsBlockCardScreenState();
}

class _StaffResidentsBlockCardScreenState
    extends State<StaffResidentsBlockCardScreen> {
  static const List<String> _reasons = ['lost', 'stolen', 'other'];
  int _reasonIndex = 0;
  bool _replacement = true;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final holderName = card?.holderName ?? '';
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsBlockCardTitle.tr()),
        body: ResidentsBlockCardBody(
          cardTitle: holderName.isNotEmpty
              ? LocaleKeys.residentsBlockCardCardOf
                  .tr(namedArgs: {'name': holderName})
              : LocaleKeys.residentsBlockCardTitle.tr(),
          cardLine: [card?.unitName, card?.serial]
              .whereType<String>()
              .where((part) => part.isNotEmpty)
              .join(' · '),
          reasons: [
            AppChoiceData(
              icon: AppIcons.searchX,
              title: LocaleKeys.residentsBlockCardLost.tr(),
              line: LocaleKeys.residentsBlockCardLostLine
                  .tr(namedArgs: {'name': holderName}),
            ),
            AppChoiceData(
              icon: AppIcons.shieldAlert,
              title: LocaleKeys.residentsBlockCardStolen.tr(),
              line: LocaleKeys.residentsBlockCardStolenLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.circleHelp,
              title: LocaleKeys.residentsBlockCardOther.tr(),
              line: LocaleKeys.residentsBlockCardOtherLine.tr(),
            ),
          ],
          onReasonSelected: (index) => _reasonIndex = index,
          onReplacementChanged: (value) => _replacement = value,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsBlockCardHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsBlockCardBlock.tr(),
            icon: AppIcons.ban,
            isLoading: isBusy,
            onPressed: () => send(
              () => serviceLocator<BlockResidentCredential>()(
                BlockResidentCredentialParams(
                  credentialId: widget.credentialId,
                  reason: _reasons[_reasonIndex],
                  replacement: _replacement,
                ),
              ),
              onSuccess: (_) {
                context.showAppMessage(
                    LocaleKeys.residentsBackendCardBlocked.tr());
                context.pop(true);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class StaffResidentsIssueCardScreen extends StatefulWidget {
  const StaffResidentsIssueCardScreen({super.key});

  @override
  State<StaffResidentsIssueCardScreen> createState() =>
      _StaffResidentsIssueCardScreenState();
}

class _StaffResidentsIssueCardScreenState
    extends State<StaffResidentsIssueCardScreen> {
  static const List<String> _kinds = ['printed_qr', 'card', 'rfid_fob'];
  final TextEditingController _residentController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  String? _membershipId;
  String _residentName = '';
  int _typeIndex = 1;

  @override
  void dispose() {
    _residentController.dispose();
    _serialController.dispose();
    super.dispose();
  }

  void _pickResident() {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) async {
          Navigator.pop(sheetContext);
          if (match.profileId == 0) return;
          final result =
              await serviceLocator<GetResidentProfile>()(match.profileId);
          if (!mounted) return;
          result.match(
            context.showFailureMessage,
            (profile) {
              final membership = profile.primaryMembership;
              setState(() {
                _membershipId = membership?.membershipId;
                _residentName = match.name;
                _residentController.text =
                    [match.name, match.unitName].whereType<String>().join('، ');
              });
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsCardsIssue.tr()),
        body: ResidentsIssueCardBody(
          initialResident: '',
          residentController: _residentController,
          serialController: _serialController,
          onResidentTap: _pickResident,
          onTypeSelected: (index) => _typeIndex = index,
          types: [
            AppChoiceData(
              icon: AppIcons.smartphone,
              title: LocaleKeys.residentsIssueCardPhone.tr(),
              line: LocaleKeys.residentsIssueCardPhoneLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.creditCard,
              title: LocaleKeys.residentsIssueCardCard.tr(),
              line: LocaleKeys.residentsIssueCardCardLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.keyRound,
              title: LocaleKeys.residentsIssueCardFob.tr(),
              line: LocaleKeys.residentsIssueCardFobLine.tr(),
            ),
          ],
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsIssueCardHint
              .tr(namedArgs: {'name': _residentName}),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsIssueCardActivate.tr(),
            icon: AppIcons.badgeCheck,
            isLoading: isBusy,
            onPressed: () {
              final membershipId = _membershipId;
              if (membershipId == null) {
                context.showAppMessage(
                    LocaleKeys.residentsBackendChooseResidentFirst.tr());
                return;
              }
              send(
                () => serviceLocator<IssueResidentCredential>()(
                  IssueResidentCredentialParams(
                    membershipId: membershipId,
                    kind: _kinds[_typeIndex],
                    serial: _serialController.text.trim().isEmpty
                        ? null
                        : _serialController.text.trim(),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendCardIssued.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class StaffResidentsEditRuleScreen extends StatefulWidget {
  const StaffResidentsEditRuleScreen({
    super.key,
    required this.ruleKind,
    this.initialRule,
  });

  final String ruleKind;
  final VisitorRuleEntity? initialRule;

  @override
  State<StaffResidentsEditRuleScreen> createState() =>
      _StaffResidentsEditRuleScreenState();
}

class _StaffResidentsEditRuleScreenState
    extends State<StaffResidentsEditRuleScreen> {
  static const List<int> _durationHours = [4, 8, 12, 24];

  late final TextEditingController _fromController = TextEditingController(
    text: _hhmm(widget.initialRule?.allowedFrom) ?? '08:00',
  );
  late final TextEditingController _toController = TextEditingController(
    text: _hhmm(widget.initialRule?.allowedUntil) ?? '23:00',
  );
  late int _durationIndex = _initialDurationIndex();
  VisitorRulesImpactEntity? _impact;

  static String? _hhmm(String? value) {
    if (value == null || value.isEmpty) return null;
    return value.length >= 5 ? value.substring(0, 5) : value;
  }

  int _initialDurationIndex() {
    final hours = widget.initialRule?.maxWindowHours;
    if (hours == null) return 2;
    final idx = _durationHours.indexOf(hours);
    return idx >= 0 ? idx : 2;
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildChange() => {
        'rules': [
          {
            'kind': widget.ruleKind,
            'allowed_from': _fromController.text.trim(),
            'allowed_until': _toController.text.trim(),
            'max_window_hours': _durationHours[_durationIndex],
            'blocked_weekdays': widget.initialRule?.blockedWeekdays ?? const [],
          },
        ],
      };

  @override
  Widget build(BuildContext context) {
    final impact = _impact;
    final impactLine = impact == null
        ? LocaleKeys.residentsBackendRulesPreview.tr()
        : LocaleKeys.residentsBackendRulesImpactSummary.tr(namedArgs: {
            'passes': ltrIsolate('${impact.affectedPasses}'),
            'owners': ltrIsolate('${impact.ownersToNotify}'),
          });
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsRulesEditTitle.tr()),
        body: ResidentsEditRuleBody(
          fromTime: _fromController.text,
          toTime: _toController.text,
          fromController: _fromController,
          toController: _toController,
          durations: [
            LocaleKeys.residentsRulesHours4.tr(),
            LocaleKeys.residentsRulesHours8.tr(),
            LocaleKeys.residentsRulesHours12.tr(),
            LocaleKeys.residentsRulesFullDay.tr(),
          ],
          initialDurationIndex: _durationIndex,
          onDurationSelected: (index) => setState(() {
            _durationIndex = index;
            _impact = null;
          }),
          impactLine: impactLine,
        ),
        pinned: AppPinnedActions(
          secondary: AppSecondaryButton(
            label: LocaleKeys.residentsBackendRulesPreview.tr(),
            icon: AppIcons.info,
            onPressed: isBusy
                ? null
                : () => send<VisitorRulesImpactEntity>(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<PreviewVisitorRulesImpact>()(
                          PreviewVisitorRulesImpactParams(
                            compoundId: compoundId,
                            change: _buildChange(),
                          ),
                        ),
                      ),
                      onSuccess: (preview) => setState(() => _impact = preview),
                    ),
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsRulesSave.tr(),
            icon: AppIcons.check,
            isLoading: isBusy,
            onPressed: () {
              final change = _buildChange();
              if (impact == null) {
                send<VisitorRulesImpactEntity>(
                  () => StaffCompound.run(
                    (compoundId) => serviceLocator<PreviewVisitorRulesImpact>()(
                      PreviewVisitorRulesImpactParams(
                        compoundId: compoundId,
                        change: change,
                      ),
                    ),
                  ),
                  onSuccess: (preview) => setState(() => _impact = preview),
                );
                return;
              }
              send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<SaveVisitorRules>()(
                    SaveVisitorRulesParams(
                      compoundId: compoundId,
                      change: change,
                      expectedImpact: impact.affectedPasses,
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendRulesSaved.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

ResultFuture<(ResidentProfileEntity, List<ResidentDocumentEntity>)>
    _loadResidentRecord(int profileId) async {
  final profile = await serviceLocator<GetResidentProfile>()(profileId);
  final documents =
      await serviceLocator<GetResidentDocumentsUseCase>()(profileId);
  return profile.flatMap(
      (value) => documents.map((rows) => (value, rows)));
}

void _openResidentDocument(BuildContext context,
    List<ResidentDocumentEntity> documents, String documentId) {
  final document =
      documents.where((row) => '${row.id}' == documentId).firstOrNull;
  final path = document?.storagePath;
  if (path == null || path.isEmpty) {
    context.showAppMessage(LocaleKeys.residentsBackendDocumentNoFile.tr());
    return;
  }
  openPhotoViewer(context, bucket: StorageFiles.idDocuments, paths: [path]);
}

class StaffResidentsUnitScreen extends StatelessWidget {
  const StaffResidentsUnitScreen({
    super.key,
    required this.unitId,
    this.unitRow,
  });

  final int unitId;
  final UnitRowEntity? unitRow;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsUnitTitle.tr());
    return AppLoadView<List<UnitHouseholdRowEntity>>(
      load: () => serviceLocator<GetUnitHousehold>()(unitId),
      backRow: backRow,
      builder: (context, members, reload) {
        final ownerRow = members
            .where((m) => m.role?.startsWith('owner') ?? false)
            .firstOrNull;
        final tenantRow = members.where((m) => m.role == 'tenant').firstOrNull;
        final unitName = unitRow?.name ?? '#$unitId';
        final statusLabel = unitRow?.suspended != null
            ? LocaleKeys.residentsUnitsSuspended.tr()
            : ResidentsBackend.occupancyLabel(unitRow?.occupancy) ??
                LocaleKeys.residentsUnitsTitle.tr();
        final owner = ownerRow == null
            ? null
            : ResidentsPersonEntity(
                id: '${ownerRow.profileId}',
                letter: firstLetter(ownerRow.name),
                name: LocaleKeys.residentsUnitOwnerLine
                    .tr(namedArgs: {'name': ownerRow.name}),
                line: ResidentsBackend.roleLabel(ownerRow.role),
              );
        final tenant = tenantRow == null
            ? null
            : ResidentsPersonEntity(
                id: '${tenantRow.profileId}',
                letter: firstLetter(tenantRow.name),
                name: LocaleKeys.residentsUnitTenantLine
                    .tr(namedArgs: {'name': tenantRow.name}),
                line: ResidentsBackend.roleLabel(tenantRow.role),
              );
        return AppScaffold(
          backRow: backRow,
          body: ResidentsUnitBody(
            statusLabel: statusLabel,
            name: unitName,
            place: unitRow?.primaryResident ?? '',
            owner: owner,
            tenant: tenant,
            facts: [
              AppInfoLineData(
                icon: AppIcons.users,
                label: LocaleKeys.residentsUnitRegisteredResidents.tr(),
                value: getMembersCountText(members.length),
              ),
            ],
            onOwnerPressed: ownerRow == null
                ? null
                : () => context.push(
                      ResidentsRoutes.owner('$unitId'),
                      extra: ownerRow.profileId,
                    ),
            onTenantPressed: tenantRow == null
                ? null
                : () => context.push(
                      ResidentsRoutes.tenant('$unitId'),
                      extra: tenantRow.profileId,
                    ),
          ),
          pinned: AppPinnedActions(
            primary: AppPrimaryButton(
              label: LocaleKeys.residentsUnitSuspend.tr(),
              icon: AppIcons.circlePause,
              onPressed: () async {
                await context.push(
                  ResidentsRoutes.suspend('$unitId'),
                  extra: unitRow,
                );
                reload();
              },
            ),
          ),
        );
      },
    );
  }
}

class StaffResidentsPermissionsScreen extends StatefulWidget {
  const StaffResidentsPermissionsScreen({
    super.key,
    required this.profileId,
    this.initialProfile,
  });

  final int profileId;
  final ResidentProfileEntity? initialProfile;

  @override
  State<StaffResidentsPermissionsScreen> createState() =>
      _StaffResidentsPermissionsScreenState();
}

class _StaffResidentsPermissionsScreenState
    extends State<StaffResidentsPermissionsScreen> {
  bool? _visitorPasses;
  bool? _familyMembers;
  bool? _facilityBooking;
  bool? _registerCars;

  void _initFrom(ResidentPermissionsEntity perms) {
    _visitorPasses ??= perms.visitorPasses;
    _familyMembers ??= perms.familyMembers;
    _facilityBooking ??= perms.facilityBooking;
    _registerCars ??= perms.registerCars;
  }

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsPermissionsTitle.tr());
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(widget.profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final membership = profile.primaryMembership;
        if (membership == null) {
          return AppScaffold(
            backRow: backRow,
            body: AppStatusBody.message(
              icon: AppIcons.shield,
              title: LocaleKeys.residentsRegistrationNone.tr(),
              line: '',
            ),
          );
        }
        _initFrom(membership.permissions);
        final name = profile.displayName(context.locale.languageCode);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsPermissionsBody(
              letter: firstLetter(name),
              name: name,
              line: membership.unitName,
              permissions: [
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsPermissionsIssuePasses.tr(),
                  line: LocaleKeys.residentsPermissionsIssuePassesLine.tr(),
                  isAllowed: _visitorPasses!,
                ),
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsRestrictAddFamily.tr(),
                  line: LocaleKeys.residentsPermissionsAddFamilyLine.tr(),
                  isAllowed: _familyMembers!,
                ),
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsRestrictFacilityBooking.tr(),
                  line: LocaleKeys.residentsPermissionsBookingLine.tr(),
                  isAllowed: _facilityBooking!,
                ),
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsRestrictRegisterCars.tr(),
                  line: LocaleKeys.residentsPermissionsCarsLine.tr(),
                  isAllowed: _registerCars!,
                ),
              ],
              onPermissionChanged: (index, value) {
                switch (index) {
                  case 0:
                    _visitorPasses = value;
                  case 1:
                    _familyMembers = value;
                  case 2:
                    _facilityBooking = value;
                  case 3:
                    _registerCars = value;
                }
              },
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.residentsPermissionsHint
                  .tr(namedArgs: {'name': name}),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsPermissionsSave.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<SetMemberPermissions>()(
                    SetMemberPermissionsParams(
                      membershipId: membership.membershipId,
                      visitorPasses: _visitorPasses!,
                      familyMembers: _familyMembers!,
                      facilityBooking: _facilityBooking!,
                      registerCars: _registerCars!,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.residentsBackendPermissionsSaved.tr());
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

class StaffResidentsRestrictScreen extends StatefulWidget {
  const StaffResidentsRestrictScreen({
    super.key,
    required this.profileId,
    this.unitId,
  });

  final int profileId;
  final int? unitId;

  @override
  State<StaffResidentsRestrictScreen> createState() =>
      _StaffResidentsRestrictScreenState();
}

class _StaffResidentsRestrictScreenState
    extends State<StaffResidentsRestrictScreen> {
  static const List<String> _reasonCodes = ['unpaid_dues', 'violation'];
  static const List<String> _serviceCodes = [
    'visitor_passes',
    'facility_booking',
    'family_members',
    'register_cars',
  ];

  int _reasonIndex = 0;
  Set<int> _selectedServices = {0, 1};

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsResidentRestrict.tr());
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(widget.profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final name = profile.displayName(context.locale.languageCode);
        final membership = profile.primaryMembership;
        final targetUnitId = widget.unitId ?? membership?.unitId;
        final existingRestriction = membership?.restrictions.firstOrNull;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsRestrictBody(
              letter: firstLetter(name),
              name: name,
              line: membership?.unitName ?? '',
              reasons: [
                AppChoiceData(
                  icon: AppIcons.wallet,
                  title: LocaleKeys.residentsRestrictUnpaid.tr(),
                  line: LocaleKeys.residentsRestrictUnpaidLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.triangleAlert,
                  title: LocaleKeys.residentsRestrictViolation.tr(),
                  line: LocaleKeys.residentsRestrictViolationLine.tr(),
                ),
              ],
              services: [
                LocaleKeys.residentsRestrictVisitorPasses.tr(),
                LocaleKeys.residentsRestrictFacilityBooking.tr(),
                LocaleKeys.residentsRestrictAddFamily.tr(),
                LocaleKeys.residentsRestrictRegisterCars.tr(),
              ],
              initialServices: _selectedServices,
              onReasonSelected: (index) => _reasonIndex = index,
              onServicesChanged: (indices) => _selectedServices = indices,
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.residentsRestrictHint.tr(),
              secondary: existingRestriction == null
                  ? null
                  : AppSecondaryButton(
                      label: LocaleKeys.residentsBackendLiftRestriction.tr(),
                      icon: AppIcons.check,
                      onPressed: isBusy
                          ? null
                          : () => send(
                                () => serviceLocator<LiftServiceRestriction>()(
                                    existingRestriction.id),
                                onSuccess: (_) {
                                  context.showAppMessage(LocaleKeys
                                      .residentsBackendRestrictionLifted
                                      .tr());
                                  context.pop();
                                },
                              ),
                    ),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsResidentRestrict.tr(),
                icon: AppIcons.circlePause,
                isLoading: isBusy,
                onPressed: targetUnitId == null || _selectedServices.isEmpty
                    ? null
                    : () => send(
                          () => serviceLocator<RestrictUnitServices>()(
                            RestrictUnitServicesParams(
                              unitId: targetUnitId,
                              reason: _reasonCodes[_reasonIndex],
                              services: [
                                for (final index in _selectedServices)
                                  _serviceCodes[index],
                              ],
                              note: null,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(LocaleKeys
                                .residentsBackendServicesRestricted
                                .tr());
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

class StaffResidentsOwnerRecordScreen extends StatelessWidget {
  const StaffResidentsOwnerRecordScreen({super.key, required this.profileId});

  final int profileId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsRecordOwnerTitle.tr());
    return AppLoadView<(ResidentProfileEntity, List<ResidentDocumentEntity>)>(
      load: () => _loadResidentRecord(profileId),
      backRow: backRow,
      builder: (context, data, reload) {
        final (profile, documents) = data;
        final name = profile.displayName(context.locale.languageCode);
        final membership = profile.memberships
                .where((m) => m.role?.startsWith('owner') ?? false)
                .firstOrNull ??
            profile.primaryMembership;
        return AppScaffold(
          backRow: backRow,
          body: ResidentsRecordBodyWidget(
            letter: firstLetter(name),
            name: name,
            line: membership?.unitName ?? '',
            facts: [
              if (profile.maskedNationalId case final id?)
                AppInfoLineData(
                  icon: AppIcons.idCard,
                  label: LocaleKeys.residentsRegistrationNationalId.tr(),
                  value: ltrIsolate(id),
                ),
              if (profile.phone case final phone?)
                AppInfoLineData(
                  icon: AppIcons.phone,
                  label: LocaleKeys.residentsRegistrationPhone.tr(),
                  value: formatPhone(phone),
                ),
              if (membership?.startsOn case final startsOn?)
                AppInfoLineData(
                  icon: AppIcons.calendar,
                  label: LocaleKeys.residentsRecordHandoverDate.tr(),
                  value: ltrIsolate(startsOn),
                ),
            ],
            documents: getResidentsDocumentEntities(
                documents, context.locale.languageCode),
            onDocumentPressed: (document) => _openResidentDocument(
                context, documents, document.id),
          ),
        );
      },
    );
  }
}

class StaffResidentsTenantRecordScreen extends StatelessWidget {
  const StaffResidentsTenantRecordScreen({super.key, required this.profileId});

  final int profileId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsRecordTenantTitle.tr());
    return AppLoadView<(ResidentProfileEntity, List<ResidentDocumentEntity>)>(
      load: () => _loadResidentRecord(profileId),
      backRow: backRow,
      builder: (context, data, reload) {
        final (profile, documents) = data;
        final name = profile.displayName(context.locale.languageCode);
        final membership =
            profile.memberships.where((m) => m.role == 'tenant').firstOrNull ??
                profile.primaryMembership;
        final leaseRange = [membership?.startsOn, membership?.endsOn]
            .whereType<String>()
            .where((part) => part.isNotEmpty)
            .join(' - ');
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsRecordBodyWidget(
              letter: firstLetter(name),
              name: name,
              line: membership?.unitName ?? '',
              facts: [
                if (profile.maskedNationalId case final id?)
                  AppInfoLineData(
                    icon: AppIcons.idCard,
                    label: LocaleKeys.residentsRegistrationNationalId.tr(),
                    value: ltrIsolate(id),
                  ),
                if (profile.phone case final phone?)
                  AppInfoLineData(
                    icon: AppIcons.phone,
                    label: LocaleKeys.residentsRegistrationPhone.tr(),
                    value: formatPhone(phone),
                  ),
                if (leaseRange.isNotEmpty)
                  AppInfoLineData(
                    icon: AppIcons.calendar,
                    label: LocaleKeys.residentsRecordLeasePeriod.tr(),
                    value: ltrIsolate(leaseRange),
                  ),
                AppInfoLineData(
                  icon: AppIcons.users,
                  label: LocaleKeys.residentsRecordFamilyMembers.tr(),
                  value: getMembersCountText(profile.totalHouseholdCount),
                ),
              ],
              documents: getResidentsDocumentEntities(
                  documents, context.locale.languageCode),
              onDocumentPressed: (document) => _openResidentDocument(
                  context, documents, document.id),
            ),
            pinned: membership == null
                ? null
                : AppPinnedActions(
                    explanation: LocaleKeys.residentsRecordTenantHint.tr(),
                    primary: AppPrimaryButton(
                      label: LocaleKeys.residentsRecordEndLease.tr(),
                      icon: AppIcons.logOut,
                      isLoading: isBusy,
                      onPressed: () {
                        final today =
                            DateTime.now().toIso8601String().substring(0, 10);
                        send(
                          () => serviceLocator<EndUnitLease>()(
                            EndUnitLeaseParams(
                              membershipId: membership.membershipId,
                              endsOn: today,
                              ownerMovesIn: false,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                                LocaleKeys.residentsBackendLeaseEnded.tr());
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

class StaffResidentsResidentScreen extends StatelessWidget {
  const StaffResidentsResidentScreen({super.key, required this.profileId});

  final int profileId;

  String _formatDues(int piastres) {
    if (piastres <= 0) return LocaleKeys.residentsRegistrationNone.tr();
    final egp = (piastres / 100).round();
    return LocaleKeys.residentsBackendProfileDuesAmount
        .tr(namedArgs: {'amount': ltrIsolate('$egp')});
  }

  List<AppInfoLineData> _factsOf(ResidentProfileEntity profile) {
    final phone = profile.phone;
    final nationalId = profile.maskedNationalId;
    return [
      AppInfoLineData(
        icon: AppIcons.users,
        label: LocaleKeys.residentsResidentFamily.tr(),
        value: getMembersCountText(profile.totalHouseholdCount),
      ),
      AppInfoLineData(
        icon: AppIcons.car,
        label: LocaleKeys.residentsResidentCars.tr(),
        value: LocaleKeys.residentsBackendProfileVehiclesCount
            .tr(namedArgs: {'count': ltrIsolate('${profile.vehicles.length}')}),
      ),
      AppInfoLineData(
        icon: AppIcons.ticket,
        label: LocaleKeys.residentsResidentPasses.tr(),
        value: LocaleKeys.residentsBackendProfileActivePassesCount
            .tr(namedArgs: {'count': ltrIsolate('${profile.activePasses}')}),
      ),
      AppInfoLineData(
        icon: AppIcons.phone,
        label: LocaleKeys.residentsRegistrationPhone.tr(),
        value: phone == null || phone.isEmpty
            ? LocaleKeys.residentsBackendNoPhone.tr()
            : profile.isPhoneMasked
                ? ltrIsolate(phone)
                : formatPhone(phone),
      ),
      if (nationalId != null && nationalId.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.idCard,
          label: LocaleKeys.residentsRegistrationNationalId.tr(),
          value: ltrIsolate(nationalId),
        ),
      AppInfoLineData(
        icon: AppIcons.wallet,
        label: LocaleKeys.residentsResidentDues.tr(),
        value: _formatDues(profile.totalOpenDuesPiastres),
      ),
      if (profile.totalRestrictionsCount > 0)
        AppInfoLineData(
          icon: AppIcons.circlePause,
          label: LocaleKeys.residentsBackendProfileRestrictions.tr(),
          value: ltrIsolate('${profile.totalRestrictionsCount}'),
        ),
      if (profile.totalSuspensionsCount > 0)
        AppInfoLineData(
          icon: AppIcons.ban,
          label: LocaleKeys.residentsBackendProfileSuspensions.tr(),
          value: ltrIsolate('${profile.totalSuspensionsCount}'),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsResidentTitle.tr());
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final name = profile.displayName(context.locale.languageCode);
        final primary = profile.primaryMembership;
        final line = [primary?.unitName, primary?.role]
            .whereType<String>()
            .where((part) => part.isNotEmpty)
            .join('، ');
        return AppScaffold(
          backRow: backRow,
          body: ResidentsProfileBodyWidget(
            letter: firstLetter(name),
            name: name,
            line: line,
            facts: _factsOf(profile),
          ),
          pinned: AppPinnedActions(
            secondary: AppSecondaryButton(
              label: LocaleKeys.residentsResidentRestrict.tr(),
              icon: AppIcons.circlePause,
              onPressed: () =>
                  context.push(ResidentsRoutes.restrict('$profileId')),
            ),
            primary: AppPrimaryButton(
              label: LocaleKeys.residentsResidentEditPermissions.tr(),
              icon: AppIcons.shield,
              onPressed: () =>
                  context.push(ResidentsRoutes.permissions('$profileId')),
            ),
          ),
        );
      },
    );
  }
}

/// «قواعد الزوار» with a backend (`visitor_rules_summary`). A rule opens
/// [StaffResidentsEditRuleScreen], which saves it with `save_visitor_rules`.
class StaffResidentsRulesScreen extends StatelessWidget {
  const StaffResidentsRulesScreen({super.key});

  static String _line(VisitorRuleEntity rule) {
    final parts = <String>[
      if (rule.allowedFrom != null && rule.allowedUntil != null)
        LocaleKeys.residentsBackendRuleHours.tr(namedArgs: {
          'from': formatClock(_hhmm(rule.allowedFrom!)),
          'until': formatClock(_hhmm(rule.allowedUntil!)),
        }),
      if (rule.maxWindowHours case final hours?)
        LocaleKeys.residentsBackendRuleMaxHours
            .tr(namedArgs: {'count': '$hours'}),
      if (rule.blockedWeekdays.isNotEmpty)
        LocaleKeys.residentsBackendRuleBlockedDays
            .tr(namedArgs: {'count': '${rule.blockedWeekdays.length}'}),
    ];
    return parts.isEmpty
        ? LocaleKeys.residentsBackendRuleNoLimit.tr()
        : parts.join(' · ');
  }

  /// `07:00:00` → `07:00`.
  static String _hhmm(String time) =>
      time.length >= 5 ? time.substring(0, 5) : time;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsMoreVisitorRules.tr());
    return AppLoadView<List<VisitorRuleEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetVisitorRules>()(compoundId)),
      backRow: backRow,
      builder: (context, rows, reload) {
        final rules = getAllVisitorRules(rows);
        return AppScaffold(
          backRow: backRow,
          body: ResidentsRulesBody(
            rules: [
              for (final rule in rules)
                ResidentsRuleEntity(
                  id: rule.kind,
                  icon: getVisitorRuleIcon(rule.kind),
                  title: getVisitorRuleKindText(rule.kind),
                  line: _line(rule),
                ),
            ],
            onRulePressed: (entity) async {
              await context.push(
                ResidentsRoutes.editRule(entity.id),
                extra: rules.firstWhere((row) => row.kind == entity.id),
              );
              reload();
            },
          ),
        );
      },
    );
  }
}

/// «الوارد» with a backend (`residents_inbox`, open complaints count).
class StaffResidentsInboxScreen extends StatelessWidget {
  const StaffResidentsInboxScreen({super.key});

  static ResultFuture<(List<ResidentsInboxRowEntity>, int, int)> _load()
      async {
    final inbox = await ResidentsBackend.loadInbox();
    final complaints = await StaffCompound.run(
      (compoundId) => serviceLocator<GetComplaints>()(
        GetComplaintsParams(compoundId: compoundId, status: 'open'),
      ),
    );
    final unread =
        await serviceLocator<GetUnreadNotificationCount>()(const NoParams());
    return inbox.map(
      (rows) => (
        rows
            .where((row) => ResidentsBackend.shownInboxKinds.contains(row.kind))
            .toList(),
        complaints.getOrElse((_) => const []).length,
        unread.getOrElse((_) => 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadView<(List<ResidentsInboxRowEntity>, int, int)>(
      load: _load,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final (rows, openComplaints, unreadCount) = data;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResidentsInboxBody(
                staffName: StaffCompound.nameOr(
                  LocaleKeys.rolesResidentsTitle.tr(),
                  languageCode: context.locale.languageCode,
                ),
                roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
                  'role': LocaleKeys.rolesResidentsTitle.tr(),
                  'post': LocaleKeys.rolesResidentsPost.tr(),
                }),
                toReviewCount: rows.length,
                openComplaintsCount: openComplaints,
                categories: getResidentsInboxCategories(rows),
                onOpenComplaintsPressed: () =>
                    context.go(ResidentsRoutes.complaints),
                onCategoryPressed: (category) async {
                  await context.push(
                      ResidentsRoutes.inboxCategory(category.kind));
                  reload();
                },
                hasUnreadNotifications: unreadCount > 0,
                onNotificationsPressed: () async {
                  await context.push(ResidentsRoutes.notifications);
                  reload();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A registration with a backend: the review data
/// (`registration_review_data`), «تفعيل» (`approve_registration_id`) and
/// «رفض» (the reasons screen).
class StaffResidentsIdReviewScreen extends StatelessWidget {
  const StaffResidentsIdReviewScreen({super.key, required this.registrationId});

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsRegistrationReviewCard.tr());
    return AppLoadView<RegistrationReviewEntity>(
      load: () => serviceLocator<GetRegistrationReview>()(registrationId),
      backRow: backRow,
      builder: (context, review, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: AppBackRow(
            title: LocaleKeys.residentsRegistrationReviewCard.tr(),
            trailingAction: review.profileId == null
                ? null
                : AppRoundIconButton(
                    icon: AppIcons.user,
                    semanticLabel:
                        LocaleKeys.residentsBackendProfileOpenProfile.tr(),
                    onPressed: () => context
                        .push(ResidentsRoutes.resident('${review.profileId}')),
                  ),
          ),
          body: ResidentsIdReviewBody(
            sides: getRegistrationPhotoSides(review),
            photoPaths: getRegistrationPhotoPaths(review),
            photoBucket: StorageFiles.idDocuments,
            facts: [
              if (review.name case final name?)
                AppInfoLineData(
                    icon: AppIcons.user,
                    label: LocaleKeys.residentsBackendKindRegistration.tr(),
                    value: name),
              if (review.maskedNationalId case final id?)
                AppInfoLineData(
                    icon: AppIcons.idCard,
                    label: LocaleKeys.residentsRegistrationNationalId.tr(),
                    value: ltrIsolate(id)),
              if (review.phone case final phone?)
                AppInfoLineData(
                    icon: AppIcons.phone,
                    label: LocaleKeys.residentsRegistrationPhone.tr(),
                    value: formatPhone(phone)),
              if (review.developerMatch case final match?)
                AppInfoLineData(
                    icon: AppIcons.shieldCheck,
                    label: LocaleKeys.residentsBackendMatch.tr(),
                    value: switch (match) {
                      'matched' => LocaleKeys.residentsBackendMatchMatched.tr(),
                      'not_matched' =>
                        LocaleKeys.residentsBackendMatchNotMatched.tr(),
                      _ => LocaleKeys.residentsBackendMatchNoRecord.tr(),
                    }),
              if (review.otherProfilesCount > 0)
                AppInfoLineData(
                    icon: AppIcons.users,
                    label: LocaleKeys.residentsRegistrationOtherAccount.tr(),
                    value: LocaleKeys.residentsBackendOtherAccounts.tr(
                        namedArgs: {
                          'count': ltrIsolate('${review.otherProfilesCount}')
                        })),
            ],
          ),
          pinned: AppPinnedActions(
            explanation: LocaleKeys.residentsIdReviewHint.tr(),
            secondary: AppSecondaryButton(
              label: LocaleKeys.residentsIdReviewReject.tr(),
              icon: AppIcons.x,
              onPressed: () => context
                  .push(ResidentsRoutes.reject(registrationId), extra: review),
            ),
            primary: AppPrimaryButton(
              label: LocaleKeys.residentsIdReviewActivate.tr(),
              icon: AppIcons.userCheck,
              isLoading: isBusy,
              onPressed: () => send(
                () => serviceLocator<ApproveRegistration>()(
                  ApproveRegistrationParams(
                    registrationId: registrationId,
                    version: review.version,
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendActivated.tr());
                  context.pop();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rejecting a registration with a backend (`reject_registration`).
class StaffResidentsRejectScreen extends StatefulWidget {
  const StaffResidentsRejectScreen({super.key, required this.review});

  final RegistrationReviewEntity review;

  @override
  State<StaffResidentsRejectScreen> createState() =>
      _StaffResidentsRejectScreenState();
}

class _StaffResidentsRejectScreenState
    extends State<StaffResidentsRejectScreen> {
  static const List<String> _reasonCodes = ['blurry', 'expired', 'mismatch'];
  late final TextEditingController _messageController =
      TextEditingController(text: LocaleKeys.residentsRejectBlurryMessage.tr());
  int _reasonIndex = 0;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsIdReviewReject.tr()),
        body: ResidentsRejectBody(
          reasons: [
            AppChoiceData(
              icon: AppIcons.imageOff,
              title: LocaleKeys.residentsRejectBlurry.tr(),
              line: LocaleKeys.residentsRejectBlurryLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.calendarX,
              title: LocaleKeys.residentsRejectExpired.tr(),
              line: LocaleKeys.residentsRejectExpiredLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.userX,
              title: LocaleKeys.residentsRejectMismatch.tr(),
              line: LocaleKeys.residentsRejectMismatchLine.tr(),
            ),
          ],
          initialMessage: _messageController.text,
          messageController: _messageController,
          onReasonChanged: (index) => _reasonIndex = index,
        ),
        pinned: AppPinnedActions(
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsRejectSend.tr(),
            icon: AppIcons.send,
            isLoading: isBusy,
            onPressed: () => send(
              () => serviceLocator<RejectRegistration>()(
                RejectRegistrationParams(
                  registrationId: widget.review.id,
                  reasonCode: _reasonCodes[_reasonIndex],
                  message: _messageController.text,
                  version: widget.review.version,
                ),
              ),
              onSuccess: (_) {
                context
                    .showAppMessage(LocaleKeys.residentsBackendRejected.tr());
                context.go(ResidentsRoutes.inbox);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A tenant request with a backend: approve (`approve_tenant_request`) or
/// ask the owner for the lease (`ask_owner_for_lease`).
class StaffResidentsTenantRequestScreen extends StatelessWidget {
  const StaffResidentsTenantRequestScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsTenantRequestTitle.tr());
    return AppLoadView<ResidentsInboxRowEntity>(
      load: () => ResidentsBackend.loadInboxRow(requestId),
      backRow: backRow,
      builder: (context, row, reload) {
        final name = row.summary.readStringOrNull('tenant_name') ??
            LocaleKeys.residentsBackendKindTenant.tr();
        final version = row.version ?? 0;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsRecordBodyWidget(
              letter: firstLetter(name),
              name: name,
              line: row.summary.readStringOrNull('unit_name') ?? '',
              facts: getTenantRequestFacts(row.summary),
              documents: getTenantRequestDocuments(row.summary),
              onDocumentPressed: (document) {
                final path = row.summary.readStringOrNull(document.id);
                if (path == null) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendDocumentNoFile.tr());
                  return;
                }
                openPhotoViewer(context,
                    bucket: StorageFiles.idDocuments, paths: [path]);
              },
            ),
            pinned: AppPinnedActions(
              secondary: AppSecondaryButton(
                label: LocaleKeys.residentsTenantRequestRequestLease.tr(),
                icon: AppIcons.fileText,
                onPressed: () => send(
                  () => serviceLocator<AskOwnerForLease>()(
                    AskOwnerForLeaseParams(
                        requestId: requestId, version: version),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.residentsBackendLeaseRequested.tr());
                    context.pop();
                  },
                ),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsTenantRequestApprove.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<ApproveTenantRequest>()(
                    ApproveTenantRequestParams(
                        requestId: requestId, version: version),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.residentsBackendTenantApproved.tr());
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

/// A classified listing with a backend: publish or reject
/// (`decide_listing`).
class StaffResidentsAdScreen extends StatelessWidget {
  const StaffResidentsAdScreen({super.key, required this.adId});

  final String adId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsAdTitle.tr());
    return AppLoadView<ResidentsInboxRowEntity>(
      load: () => ResidentsBackend.loadInboxRow(adId),
      backRow: backRow,
      builder: (context, row, reload) => AppBackendAction(
        builder: (context, isBusy, send) {
          void decide(bool publish) => send(
                () => serviceLocator<DecideListing>()(DecideListingParams(
                  listingId: adId,
                  publish: publish,
                  reason: publish
                      ? null
                      : LocaleKeys.residentsBackendAdRejectReason.tr(),
                )),
                onSuccess: (_) {
                  context.showAppMessage(publish
                      ? LocaleKeys.residentsBackendAdPublished.tr()
                      : LocaleKeys.residentsBackendAdRejected.tr());
                  context.pop();
                },
              );
          return AppScaffold(
            backRow: backRow,
            body: ResidentsAdBody(
              title: row.title ?? LocaleKeys.residentsBackendKindListing.tr(),
              description: row.summary['description']?.toString() ?? '',
              facts: getListingFacts(row.summary),
              photoPaths: row.summary.readListOfStrings('photo_paths'),
              photoBucket: StorageFiles.listings,
              explanation: LocaleKeys.residentsBackendAdExplain.tr(),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.residentsAdHint.tr(),
              secondary: AppSecondaryButton(
                label: LocaleKeys.residentsAdRejectWithReason.tr(),
                icon: AppIcons.x,
                onPressed: () => decide(false),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsAdPublish.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => decide(true),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// «الشكاوى» with a backend: open or closed (`complaints_list`).
class StaffResidentsComplaintsScreen extends StatelessWidget {
  const StaffResidentsComplaintsScreen({super.key});

  static const List<String> _statuses = ['open', 'closed'];

  static ResultFuture<Map<String, List<ComplaintRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final status in _statuses)
            serviceLocator<GetComplaints>()(
              GetComplaintsParams(compoundId: compoundId, status: status),
            ),
        ]);
        final lists = <String, List<ComplaintRowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[_statuses[i]] = results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<Map<String, List<ComplaintRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final complaints =
                lists[_statuses[filterIndex]] ?? const <ComplaintRowEntity>[];
            String labelOf(String text, String status) =>
                '$text ${ltrIsolate('${(lists[status] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResidentsComplaintsBody(
                    filters: [
                      labelOf(LocaleKeys.residentsComplaintsOpen.tr(), 'open'),
                      labelOf(
                          LocaleKeys.residentsComplaintsClosed.tr(), 'closed'),
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    complaints: [
                      for (final complaint in complaints)
                        ResidentsComplaintEntity(
                          id: complaint.id,
                          icon: AppIcons.messageSquare,
                          title: complaint.subject,
                          from: LocaleKeys.residentsComplaintsFrom
                              .tr(namedArgs: {
                            'name': [
                              complaint.complainantName,
                              complaint.unitName
                            ].whereType<String>().join('، '),
                          }),
                          time: complaint.lastMessageAt == null
                              ? ''
                              : clockOf(complaint.lastMessageAt!),
                        ),
                    ],
                    onComplaintPressed: (complaint) async {
                      await context.push(
                        ResidentsRoutes.complaint(complaint.id),
                        extra: complaints
                            .firstWhere((row) => row.id == complaint.id),
                      );
                      await reload();
                    },
                  ),
                  if (complaints.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.messageSquare,
                      title: LocaleKeys.residentsBackendNoComplaints.tr(),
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

/// One complaint with a backend: the thread (`complaint_messages`), the
/// reply bar (`post_complaint_message`) and closing (`close_complaint`).
class StaffResidentsComplaintScreen extends StatelessWidget {
  const StaffResidentsComplaintScreen({super.key, required this.complaint});

  final ComplaintRowEntity complaint;

  @override
  Widget build(BuildContext context) {
    final profileId = complaint.complainantProfileId;
    final backRow = AppBackRow(
      title: LocaleKeys.residentsComplaintTitle.tr(),
      trailingAction: profileId == null
          ? null
          : AppRoundIconButton(
              icon: AppIcons.user,
              semanticLabel:
                  LocaleKeys.residentsBackendProfileOpenProfile.tr(),
              onPressed: () =>
                  context.push(ResidentsRoutes.resident('$profileId')),
            ),
    );
    return AppLoadView<List<ComplaintMessageEntity>>(
      load: () => serviceLocator<GetComplaintMessages>()(complaint.id),
      backRow: backRow,
      refreshEvery: const Duration(seconds: 15),
      builder: (context, messages, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: ResidentsComplaintBody(
            statusIcon: AppIcons.messageSquare,
            statusLabel: complaint.isOpen
                ? LocaleKeys.residentsComplaintsOpen.tr()
                : LocaleKeys.residentsComplaintsClosed.tr(),
            title: complaint.subject,
            from: LocaleKeys.residentsComplaintsFrom.tr(namedArgs: {
              'name': [complaint.complainantName, complaint.unitName]
                  .whereType<String>()
                  .join('، '),
            }),
            messages: [
              for (final message in messages)
                ResidentsChatMessageEntity(
                  text: message.body,
                  time: message.createdAt == null
                      ? ''
                      : clockOf(message.createdAt!),
                  isFromStaff: message.isFromStaff,
                ),
            ],
          ),
          pinned: complaint.isOpen
              ? AppPinnedActions(
                  secondary: Center(
                    child: AppTextLink(
                      label: LocaleKeys.residentsComplaintCloseWithMessage.tr(),
                      onPressed: () => send(
                        () => serviceLocator<CloseComplaint>()(
                          CloseComplaintParams(
                            complaintId: complaint.id,
                            closingMessage:
                                LocaleKeys.residentsBackendClosingMessage.tr(),
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.residentsBackendComplaintClosed.tr());
                          context.pop();
                        },
                      ),
                    ),
                  ),
                  primary: AppReplyBar(
                    hint: LocaleKeys.residentsComplaintReplyHint.tr(),
                    sendLabel: LocaleKeys.residentsComplaintSend.tr(),
                    onSend: (text) {
                      if (text.trim().isEmpty) return;
                      send(
                        () => serviceLocator<PostComplaintMessage>()(
                          PostComplaintMessageParams(
                              complaintId: complaint.id, body: text),
                        ),
                        onSuccess: (_) => reload(),
                      );
                    },
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// «الوحدات» with a backend (`units_list`).
class StaffResidentsUnitsScreen extends StatelessWidget {
  const StaffResidentsUnitsScreen({super.key});

  static const List<String?> _filters = [
    null,
    'occupied',
    'rented',
    'vacant',
    'suspended',
  ];

  static ResultFuture<List<List<UnitRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in _filters)
            serviceLocator<GetUnits>()(
              GetUnitsParams(compoundId: compoundId, filter: filter),
            ),
        ]);
        final lists = <List<UnitRowEntity>>[];
        for (final result in results) {
          final failure = result.getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists.add(result.getOrElse((_) => const []));
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<List<UnitRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final units = lists[filterIndex];
            final labels = [
              LocaleKeys.commonAll.tr(),
              LocaleKeys.residentsUnitsOccupied.tr(),
              LocaleKeys.residentsUnitsRented.tr(),
              LocaleKeys.residentsUnitsVacant.tr(),
              LocaleKeys.residentsUnitsSuspended.tr(),
            ];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResidentsUnitsBody(
                    filters: [
                      for (var i = 0; i < labels.length; i++)
                        '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    units: [
                      for (final unit in units)
                        ResidentsUnitEntity(
                          id: '${unit.unitId}',
                          icon: unit.suspended != null || unit.isRestricted
                              ? AppIcons.ban
                              : AppIcons.building,
                          name: unit.name,
                          line: [
                            unit.primaryResident,
                            unit.suspended != null
                                ? LocaleKeys.residentsUnitsSuspended.tr()
                                : ResidentsBackend.occupancyLabel(unit.occupancy),
                          ]
                              .whereType<String>()
                              .join('، '),
                        ),
                    ],
                    onUnitPressed: (entity) async {
                      await context.push(
                        ResidentsRoutes.unit(entity.id),
                        extra: units
                            .firstWhere((row) => '${row.unitId}' == entity.id),
                      );
                      await reload();
                    },
                  ),
                  if (units.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.building,
                      title: LocaleKeys.residentsBackendNoUnits.tr(),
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

class ResidentsAdBody extends StatelessWidget {
  const ResidentsAdBody(
      {super.key,
      required this.title,
      required this.description,
      required this.facts,
      this.photoPaths = const [],
      this.photoBucket = '',
      this.explanation});

  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final List<String> photoPaths;
  final String photoBucket;
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (explanation case final text?) ...[
            Text(text,
                style: AppTextStyles.secondary.tint(palette.textSecondary)),
            Gap.h12,
          ],
          if (photoPaths.isEmpty)
            AppPhotoPlaceholder(
                icon: AppIcons.image,
                semanticLabel: LocaleKeys.residentsAdTitle.tr())
          else
            AppStoragePhoto(
              bucket: photoBucket,
              path: photoPaths.first,
              viewerPaths: photoPaths,
              semanticLabel: LocaleKeys.residentsAdTitle.tr(),
            ),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.section.tint(palette.text)),
                Gap.h8,
                Text(description,
                    style: AppTextStyles.body.tint(palette.textSecondary)),
                Gap.h16,
                AppInfoList(lines: facts),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResidentsBlockCardBody extends StatelessWidget {
  const ResidentsBlockCardBody({
    super.key,
    required this.cardTitle,
    required this.cardLine,
    required this.reasons,
    this.onReasonSelected,
    this.onReplacementChanged,
  });

  final String cardTitle;
  final String cardLine;
  final List<AppChoiceData> reasons;
  final ValueChanged<int>? onReasonSelected;
  final ValueChanged<bool>? onReplacementChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              icon: AppIcons.creditCard,
              title: cardTitle,
              subtitle: cardLine,
              showsChevron: false),
          Gap.h24,
          Text(LocaleKeys.residentsRestrictReason.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: reasons, onSelected: onReasonSelected),
          Gap.h12,
          AppCard(
            child: AppSelectableToggleRow(
              title: LocaleKeys.residentsBlockCardReplacement.tr(),
              line: LocaleKeys.residentsBlockCardReplacementLine.tr(),
              initialValue: true,
              onChanged: onReplacementChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class ResidentsCardsBody extends StatelessWidget {
  const ResidentsCardsBody({
    super.key,
    required this.filters,
    required this.cards,
    this.onCardPressed,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
    this.statusLabel,
  });

  final List<String> filters;
  final List<ResidentsCardEntity> cards;
  final ValueChanged<ResidentsCardEntity>? onCardPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: filters,
          initialIndex: initialFilterIndex,
          onSelected: onFilterSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final card in cards)
                AppListRowCard(
                  icon: card.icon,
                  title: card.residentName,
                  subtitle: card.line,
                  trailing: AppStatusChip(
                      icon: AppIcons.circleCheck,
                      label:
                          statusLabel ?? LocaleKeys.residentsCardsActive.tr()),
                  onTap:
                      onCardPressed == null ? null : () => onCardPressed!(card),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ResidentsComplaintBody extends StatelessWidget {
  const ResidentsComplaintBody({
    super.key,
    required this.statusIcon,
    required this.statusLabel,
    required this.title,
    required this.from,
    required this.messages,
  });

  final IconData statusIcon;
  final String statusLabel;
  final String title;
  final String from;
  final List<ResidentsChatMessageEntity> messages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResidentsComplaintHeaderCardWidget(
            statusIcon: statusIcon,
            statusLabel: statusLabel,
            title: title,
            from: from,
          ),
          Gap.h24,
          for (var i = 0; i < messages.length; i++) ...[
            if (i > 0) Gap.h12,
            AppChatBubble(
                text: messages[i].text,
                time: messages[i].time,
                isFromStaff: messages[i].isFromStaff),
          ],
        ],
      ),
    );
  }
}

class ResidentsComplaintHeaderCardWidget extends StatelessWidget {
  const ResidentsComplaintHeaderCardWidget({
    super.key,
    required this.statusIcon,
    required this.statusLabel,
    required this.title,
    required this.from,
  });

  final IconData statusIcon;
  final String statusLabel;
  final String title;
  final String from;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: statusIcon, label: statusLabel),
          Gap.h8,
          Text(title, style: AppTextStyles.navTitle.tint(palette.text)),
          Gap.h4,
          Text(from,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ),
    );
  }
}

class ResidentsComplaintsBody extends StatelessWidget {
  const ResidentsComplaintsBody(
      {super.key,
      required this.filters,
      required this.complaints,
      this.onComplaintPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<ResidentsComplaintEntity> complaints;
  final ValueChanged<ResidentsComplaintEntity>? onComplaintPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.residentsComplaintsTitle.tr(),
          subtitle: LocaleKeys.residentsComplaintsSubtitle.tr(),
        ),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final complaint in complaints)
                AppListRowCard(
                  icon: complaint.icon,
                  title: complaint.title,
                  subtitle: complaint.from,
                  trailing: AppRowTimeTrailing(time: complaint.time),
                  onTap: onComplaintPressed == null
                      ? null
                      : () => onComplaintPressed!(complaint),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ResidentsEditRuleBody extends StatelessWidget {
  const ResidentsEditRuleBody({
    super.key,
    required this.fromTime,
    required this.toTime,
    required this.durations,
    required this.initialDurationIndex,
    required this.impactLine,
    this.fromController,
    this.toController,
    this.onDurationSelected,
  });

  final String fromTime;
  final String toTime;
  final List<String> durations;
  final int initialDurationIndex;
  final String impactLine;
  final TextEditingController? fromController;
  final TextEditingController? toController;
  final ValueChanged<int>? onDurationSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: LocaleKeys.residentsRulesFromHour.tr(),
                        icon: AppIcons.clock,
                        controller: fromController,
                        initialValue: fromController == null ? fromTime : null,
                        keyboardType: TextInputType.datetime,
                        isLeftToRight: true,
                      ),
                    ),
                    Gap.w8,
                    Expanded(
                      child: AppTextField(
                        label: LocaleKeys.residentsRulesToHour.tr(),
                        icon: AppIcons.clock,
                        controller: toController,
                        initialValue: toController == null ? toTime : null,
                        keyboardType: TextInputType.datetime,
                        isLeftToRight: true,
                      ),
                    ),
                  ],
                ),
                Gap.h16,
                Text(LocaleKeys.residentsRulesMaxVisit.tr(),
                    style: AppTextStyles.label
                        .tint(context.palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: durations,
                    initialIndex: initialDurationIndex,
                    onSelected: onDurationSelected,
                    isOnCard: true),
              ],
            ),
          ),
          Gap.h12,
          AppDarkInfoCard(
              icon: AppIcons.info,
              title: LocaleKeys.residentsRulesImpact.tr(),
              line: impactLine),
        ],
      ),
    );
  }
}

class ResidentsIdReviewBody extends StatelessWidget {
  const ResidentsIdReviewBody({
    super.key,
    required this.sides,
    required this.facts,
    this.photoPaths = const [],
    this.photoBucket = '',
  });

  final List<String> sides;
  final List<AppInfoLineData> facts;
  final List<String> photoPaths;
  final String photoBucket;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photoPaths.isEmpty) ...[
            if (sides.isNotEmpty) ...[
              AppSelectableSegmentedControl(labels: sides),
              Gap.h12,
            ],
            AppPhotoPlaceholder(
                icon: AppIcons.idCard,
                semanticLabel:
                    LocaleKeys.residentsRegistrationReviewCard.tr()),
          ] else
            BlocProvider(
              create: (_) => SelectionCubit(),
              child: BlocBuilder<SelectionCubit, int>(
                builder: (context, sideIndex) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (sides.length > 1) ...[
                      AppSelectableSegmentedControl(
                        labels: sides,
                        initialIndex: sideIndex,
                        onSelected: context.read<SelectionCubit>().select,
                      ),
                      Gap.h12,
                    ],
                    AppStoragePhoto(
                      bucket: photoBucket,
                      path: photoPaths[sideIndex.clamp(0, photoPaths.length - 1)],
                      viewerPaths: photoPaths,
                      semanticLabel:
                          LocaleKeys.residentsRegistrationReviewCard.tr(),
                    ),
                  ],
                ),
              ),
            ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}

class ResidentsInboxBody extends StatelessWidget {
  const ResidentsInboxBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.toReviewCount,
    required this.openComplaintsCount,
    required this.categories,
    this.onToReviewPressed,
    this.onOpenComplaintsPressed,
    this.onCategoryPressed,
    this.onNotificationsPressed,
    this.hasUnreadNotifications = false,
  });

  final String staffName;
  final String roleLine;
  final int toReviewCount;
  final int openComplaintsCount;
  final List<ResidentsInboxCategoryEntity> categories;
  final VoidCallback? onToReviewPressed;
  final VoidCallback? onOpenComplaintsPressed;
  final ValueChanged<ResidentsInboxCategoryEntity>? onCategoryPressed;
  final VoidCallback? onNotificationsPressed;
  final bool hasUnreadNotifications;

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
                hasUnreadNotifications: hasUnreadNotifications,
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$toReviewCount',
                  label: LocaleKeys.residentsInboxToReview.tr(),
                  onTap: onToReviewPressed,
                ),
                endTile: AppLimeTile(
                  number: '$openComplaintsCount',
                  label: LocaleKeys.residentsInboxOpenComplaints.tr(),
                  onTap: onOpenComplaintsPressed,
                ),
              ),
            ],
          ),
        ),
        Gap.h16,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (var index = 0; index < categories.length; index += 2)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final category in categories.skip(index).take(2)) ...[
                      if (category != categories[index]) Gap.w8,
                      Expanded(
                        child: ResidentsInboxCategoryTileWidget(
                          category: category,
                          onPressed: onCategoryPressed == null
                              ? null
                              : () => onCategoryPressed!(category),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ResidentsInboxCategoryTileWidget extends StatelessWidget {
  const ResidentsInboxCategoryTileWidget(
      {super.key, required this.category, this.onPressed});

  final ResidentsInboxCategoryEntity category;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: category.title,
      builder: (context, pressed) => Container(
        padding: EdgeInsets.all(AppSpace.s16),
        decoration: BoxDecoration(
          border: palette.cardBorder,
          color: pressed ? palette.pressed : palette.card,
          borderRadius: AppRadii.cardAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: AppSizes.avatar,
                  height: AppSizes.avatar,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      border: palette.circleBorder,
                      color: palette.circle, shape: BoxShape.circle),
                  child: Icon(category.icon,
                      size: AppSizes.icon, color: palette.iconPlain),
                ),
                const Spacer(),
                Text(ltrIsolate('${category.count}'),
                    style: AppTextStyles.bigNumber.tint(palette.text)),
              ],
            ),
            Gap.h12,
            Text(category.title,
                style: AppTextStyles.rowTitle.tint(palette.text),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class ResidentsIssueCardBody extends StatelessWidget {
  const ResidentsIssueCardBody({
    super.key,
    required this.initialResident,
    required this.types,
    this.residentController,
    this.onResidentTap,
    this.onTypeSelected,
    this.serialController,
  });

  final String initialResident;
  final List<AppChoiceData> types;
  final TextEditingController? residentController;
  final VoidCallback? onResidentTap;
  final ValueChanged<int>? onTypeSelected;
  final TextEditingController? serialController;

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
                AppTextField(
                  label: LocaleKeys.residentsIssueCardResident.tr(),
                  icon: AppIcons.search,
                  controller: residentController,
                  initialValue:
                      residentController == null ? initialResident : null,
                  isReadOnly: onResidentTap != null,
                  onTap: onResidentTap,
                ),
                if (serialController != null) ...[
                  Gap.h12,
                  AppTextField(
                    label: LocaleKeys.residentsBackendSerialLabel.tr(),
                    icon: AppIcons.creditCard,
                    controller: serialController,
                    isLeftToRight: true,
                  ),
                ],
              ],
            ),
          ),
          Gap.h24,
          Text(LocaleKeys.residentsIssueCardType.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: types, onSelected: onTypeSelected),
        ],
      ),
    );
  }
}

class ResidentsListBody extends StatelessWidget {
  const ResidentsListBody({
    super.key,
    required this.filters,
    required this.residents,
    this.onResidentPressed,
    this.searchController,
    this.onSearchChanged,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<ResidentsPersonEntity> residents;
  final ValueChanged<ResidentsPersonEntity>? onResidentPressed;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.residentsListTitle.tr(),
            subtitle: LocaleKeys.residentsListSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppTextField(
              icon: AppIcons.search,
              hint: LocaleKeys.residentsListSearch.tr(),
              controller: searchController,
              onChanged: onSearchChanged,
              isOnPage: true),
        ),
        Gap.h20,
        AppSelectableFilterChipRow(
          labels: filters,
          initialIndex: initialFilterIndex,
          onSelected: onFilterSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final resident in residents)
                AppListRowCard(
                  letter: resident.letter,
                  title: resident.name,
                  subtitle: resident.line,
                  onTap: onResidentPressed == null
                      ? null
                      : () => onResidentPressed!(resident),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ResidentsMoreBody extends StatelessWidget {
  const ResidentsMoreBody(
      {super.key,
      this.onCardsPressed,
      this.onVisitorRulesPressed,
      this.onSignOutPressed});

  final VoidCallback? onCardsPressed;
  final VoidCallback? onVisitorRulesPressed;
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
                    icon: AppIcons.creditCard,
                    title: LocaleKeys.residentsMoreCards.tr(),
                    onTap: onCardsPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.users,
                    title: LocaleKeys.residentsMoreVisitorRules.tr(),
                    onTap: onVisitorRulesPressed,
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

class ResidentsPermissionsBody extends StatelessWidget {
  const ResidentsPermissionsBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.permissions,
    this.onPermissionChanged,
  });

  final String letter;
  final String name;
  final String line;
  final List<ResidentsPermissionEntity> permissions;
  final void Function(int index, bool value)? onPermissionChanged;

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
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LocaleKeys.residentsPermissionsCanDo.tr(),
                  style:
                      AppTextStyles.label.tint(context.palette.textSecondary),
                ),
                for (var i = 0; i < permissions.length; i++) ...[
                  Gap.h8,
                  AppSelectableToggleRow(
                    title: permissions[i].title,
                    line: permissions[i].line,
                    initialValue: permissions[i].isAllowed,
                    onChanged: onPermissionChanged == null
                        ? null
                        : (value) => onPermissionChanged!(i, value),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResidentsRejectBody extends StatelessWidget {
  const ResidentsRejectBody(
      {super.key,
      required this.reasons,
      required this.initialMessage,
      this.onReasonChanged,
      this.messageController});

  final List<AppChoiceData> reasons;
  final String initialMessage;
  final ValueChanged<int>? onReasonChanged;
  final TextEditingController? messageController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSelectionCardList(
              options: reasons, onSelected: onReasonChanged),
          Gap.h12,
          AppCard(
            child: AppNoteField(
              label: LocaleKeys.residentsRejectMessage.tr(),
              controller: messageController,
              initialValue: initialMessage,
              isOnCard: true,
            ),
          ),
        ],
      ),
    );
  }
}

class ResidentsRestrictBody extends StatelessWidget {
  const ResidentsRestrictBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.reasons,
    required this.services,
    required this.initialServices,
    this.onReasonSelected,
    this.onServicesChanged,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppChoiceData> reasons;
  final List<String> services;
  final Set<int> initialServices;
  final ValueChanged<int>? onReasonSelected;
  final ValueChanged<Set<int>>? onServicesChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h24,
          Text(LocaleKeys.residentsRestrictReason.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: reasons, onSelected: onReasonSelected),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.residentsRestrictServices.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppMultiSelectChipWrap(
                    labels: services,
                    initialSelected: initialServices,
                    onChanged: onServicesChanged,
                    isOnCard: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResidentsRulesBody extends StatelessWidget {
  const ResidentsRulesBody(
      {super.key, required this.rules, this.onRulePressed});

  final List<ResidentsRuleEntity> rules;
  final ValueChanged<ResidentsRuleEntity>? onRulePressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.residentsRulesAppliesTo.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary),
          ),
          Gap.h12,
          AppSpacedColumn(
            children: [
              for (final rule in rules)
                AppListRowCard(
                  icon: rule.icon,
                  title: rule.title,
                  subtitle: rule.line,
                  onTap:
                      onRulePressed == null ? null : () => onRulePressed!(rule),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ResidentsDocumentsCardWidget extends StatelessWidget {
  const ResidentsDocumentsCardWidget(
      {super.key, required this.documents, this.label, this.onDocumentPressed});

  final List<ResidentsDocumentEntity> documents;
  final String? label;
  final ValueChanged<ResidentsDocumentEntity>? onDocumentPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label ?? LocaleKeys.residentsRecordDocuments.tr(),
            style: AppTextStyles.label.tint(context.palette.textSecondary),
          ),
          if (documents.isEmpty) ...[
            Gap.h8,
            Text(
              LocaleKeys.residentsBackendNoDocuments.tr(),
              style: AppTextStyles.secondary.tint(context.palette.textSecondary),
            ),
          ],
          for (final document in documents) ...[
            Gap.h8,
            AppDocumentRow(
              icon: document.icon,
              name: document.name,
              status: document.status,
              isAttached: document.isAttached,
              viewLabel: LocaleKeys.commonView.tr(),
              captureLabel: LocaleKeys.commonCapture.tr(),
              onView: () => onDocumentPressed?.call(document),
              onCapture: () => onDocumentPressed?.call(document),
            ),
          ],
        ],
      ),
    );
  }
}

class ResidentsProfileBodyWidget extends StatelessWidget {
  const ResidentsProfileBodyWidget({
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
          AppPersonHeroCard(letter: letter, name: name, line: line),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}

class ResidentsRecordBodyWidget extends StatelessWidget {
  const ResidentsRecordBodyWidget({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.facts,
    required this.documents,
    this.header,
    this.onDocumentPressed,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppInfoLineData> facts;
  final List<ResidentsDocumentEntity> documents;
  final Widget? header;
  final ValueChanged<ResidentsDocumentEntity>? onDocumentPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[header!, Gap.h16],
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
          Gap.h12,
          ResidentsDocumentsCardWidget(
              documents: documents, onDocumentPressed: onDocumentPressed),
        ],
      ),
    );
  }
}

class ResidentsSuspendBody extends StatelessWidget {
  const ResidentsSuspendBody({
    super.key,
    required this.unitName,
    required this.unitLine,
    required this.reasons,
    required this.fromDate,
    required this.toDate,
    this.onReasonSelected,
    this.fromController,
    this.toController,
    this.initialReasonIndex = 0,
    this.toHint,
    this.onFromPressed,
    this.onToPressed,
  });

  final String unitName;
  final String unitLine;
  final List<AppChoiceData> reasons;
  final String fromDate;
  final String toDate;
  final ValueChanged<int>? onReasonSelected;
  final TextEditingController? fromController;
  final TextEditingController? toController;
  final int initialReasonIndex;
  final String? toHint;
  final VoidCallback? onFromPressed;
  final VoidCallback? onToPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListRowCard(
              icon: AppIcons.building,
              title: unitName,
              subtitle: unitLine,
              showsChevron: false),
          Gap.h24,
          Text(LocaleKeys.residentsRestrictReason.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: reasons,
              initialIndex: initialReasonIndex,
              onSelected: onReasonSelected),
          Gap.h12,
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.residentsSuspendFrom.tr(),
                    icon: AppIcons.calendar,
                    controller: fromController,
                    initialValue: fromController == null ? fromDate : null,
                    isLeftToRight: fromController != null,
                    isReadOnly: onFromPressed != null,
                    onTap: onFromPressed,
                  ),
                ),
                Gap.w8,
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.residentsSuspendTo.tr(),
                    icon: AppIcons.calendar,
                    controller: toController,
                    initialValue: toController == null ? toDate : null,
                    isLeftToRight: toController != null,
                    hint: toHint,
                    isReadOnly: onToPressed != null,
                    onTap: onToPressed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResidentsTransferBuyerBody extends StatelessWidget {
  const ResidentsTransferBuyerBody({
    super.key,
    required this.step,
    required this.name,
    required this.nationalId,
    required this.phone,
    required this.documents,
    this.onDocumentPressed,
  });

  final String step;
  final String name;
  final String nationalId;
  final String phone;
  final List<ResidentsDocumentEntity> documents;
  final ValueChanged<ResidentsDocumentEntity>? onDocumentPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(step, style: AppTextStyles.rowTitle.tint(context.palette.text)),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                    label: LocaleKeys.residentsTransferNameAsId.tr(),
                    icon: AppIcons.user,
                    initialValue: name),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.residentsRegistrationNationalId.tr(),
                  icon: AppIcons.idCard,
                  initialValue: nationalId,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(14)
                  ],
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.residentsRegistrationPhone.tr(),
                  icon: AppIcons.phone,
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11)
                  ],
                ),
              ],
            ),
          ),
          Gap.h12,
          ResidentsDocumentsCardWidget(
            label: LocaleKeys.residentsTransferBuyerCard.tr(),
            documents: documents,
            onDocumentPressed: onDocumentPressed,
          ),
        ],
      ),
    );
  }
}

class ResidentsTransferContractBody extends StatelessWidget {
  const ResidentsTransferContractBody({
    super.key,
    required this.step,
    required this.types,
    required this.date,
    required this.documents,
  });

  final String step;
  final List<AppChoiceData> types;
  final String date;
  final List<ResidentsDocumentEntity> documents;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(step, style: AppTextStyles.rowTitle.tint(context.palette.text)),
          Gap.h12,
          AppSelectableSelectionCardList(options: types),
          Gap.h12,
          AppCard(
            child: AppTextField(
              label: LocaleKeys.residentsTransferDate.tr(),
              icon: AppIcons.calendar,
              initialValue: date,
            ),
          ),
          Gap.h12,
          ResidentsDocumentsCardWidget(documents: documents),
        ],
      ),
    );
  }
}

class ResidentsTransferStepHeaderWidget extends StatelessWidget {
  const ResidentsTransferStepHeaderWidget(
      {super.key, required this.step, required this.title});

  final String step;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step, style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h4,
        Text(title, style: AppTextStyles.section.tint(palette.text)),
      ],
    );
  }
}

class ResidentsUnitBody extends StatelessWidget {
  const ResidentsUnitBody({
    super.key,
    required this.statusLabel,
    required this.name,
    required this.place,
    this.owner,
    this.tenant,
    required this.facts,
    this.onOwnerPressed,
    this.onTenantPressed,
  });

  final String statusLabel;
  final String name;
  final String place;
  final ResidentsPersonEntity? owner;
  final ResidentsPersonEntity? tenant;
  final List<AppInfoLineData> facts;
  final VoidCallback? onOwnerPressed;
  final VoidCallback? onTenantPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(icon: AppIcons.keyRound, label: statusLabel),
            title: name,
            line: place,
          ),
          if (owner != null || tenant != null) ...[
            Gap.h12,
            AppSpacedColumn(
              children: [
                if (owner case final person?)
                  AppListRowCard(
                      letter: person.letter,
                      title: person.name,
                      subtitle: person.line,
                      onTap: onOwnerPressed),
                if (tenant case final person?)
                  AppListRowCard(
                      letter: person.letter,
                      title: person.name,
                      subtitle: person.line,
                      onTap: onTenantPressed),
              ],
            ),
          ],
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}

class ResidentsUnitsBody extends StatelessWidget {
  const ResidentsUnitsBody(
      {super.key,
      required this.filters,
      required this.units,
      this.onUnitPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<ResidentsUnitEntity> units;
  final ValueChanged<ResidentsUnitEntity>? onUnitPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.residentsUnitsTitle.tr(),
            subtitle: LocaleKeys.residentsUnitsSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppTextField(
              icon: AppIcons.search,
              hint: LocaleKeys.residentsUnitsSearch.tr(),
              isOnPage: true),
        ),
        Gap.h20,
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final unit in units)
                AppListRowCard(
                  icon: unit.icon,
                  title: unit.name,
                  subtitle: unit.line,
                  onTap:
                      onUnitPressed == null ? null : () => onUnitPressed!(unit),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
