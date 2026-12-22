import 'package:equatable/equatable.dart';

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
    this.idKind, //
    this.frontPath, //
    this.backPath, //
  });

  final String id;
  final int version;
  final int? profileId;
  final String? idKind; //
  final String? frontPath; //
  final String? backPath; //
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
    this.isPhoneMasked = false, //
    this.memberships = const [],
    this.vehicles = const [],
    this.activePasses = 0,
  });

  final int profileId;
  final String? nameAr;
  final String? nameEn;
  final String? maskedNationalId;
  final String? phone;
  final bool isPhoneMasked; //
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
        isPhoneMasked, //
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
