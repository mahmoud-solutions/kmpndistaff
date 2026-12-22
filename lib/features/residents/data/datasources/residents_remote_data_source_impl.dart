import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/resident_document_entity.dart'; //
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/unit_suspension_entity.dart'; //
import 'residents_remote_data_source.dart';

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
      idKind: json.readStringOrNull('id_kind'), //
      frontPath: json.readStringOrNull('front_path'), //
      backPath: json.readStringOrNull('back_path'), //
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
      isPhoneMasked: json.readBoolOrDefault('phone_masked'), //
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
  Future<List<ResidentDocumentEntity>> getResidentDocuments( //
      int profileId) async { //
    final rows = await _rpc.callRpcFunctionReturningList( //
      'resident_documents', //
      {'p_profile_id': profileId}, //
    ); //
    return [ //
      for (final row in rows) //
        ResidentDocumentEntity( //
          id: row.readIntOrNull('document_id') ?? 0, //
          kind: row.readStringOrDefault('kind', 'other'), //
          hasFile: row.readBoolOrDefault('has_file'), //
          titleArabic: row.readStringOrNull('title_a'), //
          titleEnglish: row.readStringOrNull('title_e'), //
          unitName: row.readStringOrNull('unit_name'), //
          docDate: row.readLocalDateTimeOrNull('doc_date'), //
          expiryDate: row.readLocalDateTimeOrNull('expiry_date'), //
          reviewStatus: row.readStringOrNull('review_status'), //
          storagePath: row.readStringOrNull('storage_path'), //
        ), //
    ]; //
  } //

  @override
  Future<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId) async { //
    final rows = await _rpc.callRpcFunctionReturningList( //
      'unit_active_suspension', //
      {'p_unit_id': unitId}, //
    ); //
    if (rows.isEmpty) return null; //
    final row = rows.first; //
    return UnitSuspensionEntity( //
      id: row.readStringOrDefault('suspension_id'), //
      kind: row.readStringOrDefault('kind'), //
      startsOn: row.readLocalDateTimeOrNull('starts_on'), //
      endsOn: row.readLocalDateTimeOrNull('ends_on'), //
    ); //
  } //
}
