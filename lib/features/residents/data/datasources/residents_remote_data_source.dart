import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/resident_document_entity.dart'; //
import '../../domain/entities/unit_suspension_entity.dart'; //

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

  Future<List<ResidentDocumentEntity>> getResidentDocuments(int profileId); //

  Future<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId); //
}
