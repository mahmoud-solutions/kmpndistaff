import '../../../../core/result/result.dart';
import '../entities/resident_document_entity.dart'; //
import '../entities/residents_backend_entities.dart';
import '../entities/unit_suspension_entity.dart'; //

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

  ResultFuture<List<ResidentDocumentEntity>> getResidentDocuments( //
      int profileId); //

  ResultFuture<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId); //
}
