import '../../../../core/result/result.dart';
import '../../domain/entities/resident_document_entity.dart'; //
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/unit_suspension_entity.dart'; //
import '../../domain/repositories/residents_repository.dart';
import '../datasources/residents_remote_data_source.dart';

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
  ResultFuture<List<ResidentDocumentEntity>> getResidentDocuments( //
          int profileId) => //
      runAndCatchFailure(() => _remote.getResidentDocuments(profileId)); //

  @override
  ResultFuture<UnitSuspensionEntity?> getUnitActiveSuspension(int unitId) => //
      runAndCatchFailure(() => _remote.getUnitActiveSuspension(unitId)); //
}
